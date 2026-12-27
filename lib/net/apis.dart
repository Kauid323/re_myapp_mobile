// 本文件是基于 proto 协议定义（full.proto）和 Dart AOT 反汇编痕迹（asm/myapp_mobile/net/apis.dart）
// 重建的网络层实现，不是对原 APK 的逐字节还原。所有反汇编注释、asm 片段均未照抄，仅提取了：
// 类名/方法名、API 路径字符串、HTTP method（GET/POST）、请求使用的 Dio 实例（json / protobuf）。
// 具体参数名/字段来源在反汇编中为寄存器与栈帧操作，无法精确还原，均按 proto 消息字段 + 方法语义重建。

import 'package:dio/dio.dart';
import 'package:fixnum/fixnum.dart';

import 'package:myapp_mobile/common/global.dart';
import 'package:myapp_mobile/proto/common/common.pb.dart';
import 'package:myapp_mobile/proto/common/common.pbenum.dart';
import 'package:myapp_mobile/proto/user.pb.dart';
import 'package:myapp_mobile/proto/message.pb.dart';
import 'package:myapp_mobile/proto/bot.pb.dart';
import 'package:myapp_mobile/proto/conversation.pb.dart';
import 'package:myapp_mobile/proto/friend.pb.dart';
import 'package:myapp_mobile/proto/group.pb.dart';
import 'package:myapp_mobile/proto/medal.pb.dart';

/// 统一网络异常：网络层出现的异常（连接失败/超时/非 2xx 状态码等）都包装成这个类型抛出，
/// 调用方只需要 catch 这一种异常即可。
class NetException implements Exception {
  NetException({required this.message, this.statusCode, this.code, this.cause});

  /// 友好的错误描述
  final String message;

  /// HTTP 状态码，拿不到时为 null（比如连接超时、DNS 解析失败）
  final int? statusCode;

  /// 业务错误码（部分接口在 ResponseHeader.code 里带的状态，这里先不强行解析 protobuf
  /// body，只在上层按需解析，此字段预留）
  final int? code;

  /// 原始异常，便于排查问题
  final Object? cause;

  @override
  String toString() =>
      'NetException(statusCode: $statusCode, code: $code, message: $message)';
}

/// 网络层单例：持有两个 [Dio] 实例。
///
/// - [dio]：`Content-Type: application/json`，用于大多数 REST 接口。
/// - [dioProto]：`Content-Type: application/x-protobuf`，`responseType` 为
///   [ResponseType.bytes]，用于 protobuf 接口，响应体自行用对应 Response 类的
///   `mergeFromBuffer()` / `fromBuffer()` 解析。
///
/// 两个实例都通过拦截器统一注入 `token`（取自 [Global.token]）和 `accept` 请求头。
class NetDio {
  /// 反汇编与 CONTRACT.md 里描述的调用习惯是 `NetDio()` 直接构造（反汇编能看到
  /// `AllocateNetDioStub` 后紧接 `bl NetDio::NetDio`），实际是单例，这里用 factory
  /// 构造把 `NetDio()` 重定向到 [instance]，这样 `NetDio()` 和 `NetDio.instance`
  /// 两种写法都能编译通过、指向同一个单例，避免各页面模块各写各的。
  factory NetDio() => instance;

  NetDio._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        contentType: 'application/json',
      ),
    );
    dioProto = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        contentType: 'application/x-protobuf',
        responseType: ResponseType.bytes,
      ),
    );
    for (final d in <Dio>[dio, dioProto]) {
      d.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            options.headers['token'] = Global.token;
            // 修正：反汇编原文（net/apis.dart 反汇编 0x52ba00~0x52ba14）紧跟在
            // "accept" 字符串后面的字面量就是 "application/x-protobuf"，不是
            // 之前猜的 "application/json"——用错的 Accept 头会导致走 dioProto
            // 的接口（包括 v1/conversation/list 会话列表）拿到服务端按
            // Accept 协商返回的非预期响应体，而 ConversationListResponse
            // .fromBuffer() 在非 protobuf 字节上解析失败/返回空数据，这正是
            // "打开 App 解析不了会话"的根因。
            options.headers['accept'] = 'application/x-protobuf';
            handler.next(options);
          },
        ),
      );
    }
  }

  static final NetDio instance = NetDio._internal();

  static const String _baseUrl = 'https://chat-go.jwzhd.com/';

  late final Dio dio;
  late final Dio dioProto;

  // ---------------------------------------------------------------------
  // 内部工具方法
  // ---------------------------------------------------------------------

  /// 统一发起请求并做错误处理：网络异常/非 2xx 状态码都会被包装成 [NetException] 抛出。
  Future<T> _run<T>(
    Future<Response> Function() request,
    T Function(Response response) parse,
  ) async {
    try {
      final response = await request();
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw NetException(
          message: '请求失败：HTTP $status',
          statusCode: status,
        );
      }
      return parse(response);
    } on NetException {
      rethrow;
    } on DioError catch (e) {
      throw NetException(
        message: e.message ?? '网络请求异常',
        statusCode: e.response?.statusCode,
        cause: e,
      );
    } catch (e) {
      throw NetException(message: '请求处理异常: $e', cause: e);
    }
  }

  /// protobuf 响应体统一取 bytes。
  List<int> _bytes(Response response) {
    final data = response.data;
    if (data is List<int>) return data;
    throw NetException(message: 'protobuf 响应体类型异常: ${data.runtimeType}');
  }

  /// 统一发起 protobuf POST 请求，绕开 dio 4.x `DefaultTransformer` 对二进制
  /// body 的破坏性处理。
  ///
  /// `dio` 4.x 的 `DefaultTransformer.transformRequest` 对非 JSON
  /// contentType、非 String、非 Map 的 `data` 一律走 `data.toString()`
  /// 分支（见 pub.dev 文档：`return data.toString();`）。我们这里的 `data`
  /// 是 `writeToBuffer()` 产出的 `List<int>`/`Uint8List`，`toString()` 出来
  /// 的是形如 `"[10, 3, 97, 98, 99]"` 这种十进制数字的字面量字符串，根本不是
  /// 原始二进制——服务端收到的从来都不是合法 protobuf，这才是会话列表/通讯录
  /// （以及其它所有 protobuf 写接口）一直报"请求参数错误"的真正原因，跟
  /// RequestHeader、accept 头都没关系（full.proto 原文也写明 RequestHeader
  /// "事实上没什么用，客户端可不填"）。
  ///
  /// 解法：给这次请求单独指定 `requestEncoder`，无视 transformer 产出的那个
  /// 被污染的字符串参数，直接返回我们已经序列化好的原始 `bytes`，这样最终进
  /// `HttpClientAdapter` 的字节就是真正的 protobuf 数据。
  Future<Response> _postProto(String path, List<int> bytes) {
    return dioProto.post(
      path,
      data: bytes,
      options: Options(requestEncoder: (_, __) => bytes),
    );
  }

  /// 构造请求体里的 `RequestHeader`（`req_id`/`user_id`）。
  ///
  /// 更正（核对 full.proto 原文后）：`RequestHeader` 官方原文明确标注"事实上
  /// 没什么用，客户端可不填（官方自己都不填）"，不是触发"请求参数错误"的原因
  /// ——之前这里的注释说这是根因是错的，真正原因见 [_postProto]。这里继续顺带
  /// 把 user_id 填上纯粹是"不填也没坏处、填了更贴近完整字段"，不是必需项，
  /// 不要再把它当成关键修复点。
  RequestHeader _reqHeader() {
    final header = RequestHeader();
    final String idStr = Global.userInfo.userId;
    if (idStr.isNotEmpty) {
      try {
        header.userId = Int64.parseInt(idStr);
      } catch (_) {
        // 解析失败就不设置 user_id，不影响其余字段/请求本身。
      }
    }
    return header;
  }

  // ---------------------------------------------------------------------
  // 用户 / 登录注册
  // ---------------------------------------------------------------------

  /// 邮箱登录。
  // TODO(rebuild): 反汇编中该接口走 json dio 实例而非 protobuf，proto 里也没有专门的
  // EmailLogin Request/Response message，这里按 CONTRACT.md 第 2 节"简单接口用
  // Map + Response"的约定实现，返回原始 [Response] 由调用方自行解析 token/userInfo 字段。
  Future<Response> emailLoginApi({
    required String email,
    required String password,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/user/email-login',
        data: {
          'email': email,
          'password': password,
        },
      ),
      (resp) => resp,
    );
  }

  /// 邮箱注册。
  // TODO(rebuild): 同 emailLoginApi，proto 未定义对应 message，使用 Map + Response。
  Future<Response> emailRegisterApi({
    required String email,
    required String password,
    required String verifyCode,
    String? nickname,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/user/email-register',
        data: {
          'email': email,
          'password': password,
          'code': verifyCode,
          if (nickname != null) 'nickname': nickname,
        },
      ),
      (resp) => resp,
    );
  }

  /// 忘记密码 / 重置密码。
  // TODO(rebuild): proto 未定义对应 message，使用 Map + Response。
  Future<Response> forgetPasswordApi({
    required String email,
    required String password,
    required String verifyCode,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/user/forget-password',
        data: {
          'email': email,
          'password': password,
          'code': verifyCode,
        },
      ),
      (resp) => resp,
    );
  }

  /// 验证码（手机号）登录。
  // TODO(rebuild): 反汇编里该函数的外层包装签名显示接收 3 个 String 参数，猜测对应
  // 手机号/验证码/设备标识一类字段；proto 未定义对应 message，使用 Map + Response。
  Future<Response> captchaLoginApi({
    required String mobile,
    required String verifyCode,
    String? deviceId,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/user/verification-login',
        data: {
          'mobile': mobile,
          'code': verifyCode,
          if (deviceId != null) 'deviceId': deviceId,
        },
      ),
      (resp) => resp,
    );
  }

  /// 获取手机号验证码。
  // TODO(rebuild): 路径字符串反汇编原文为 "v1/verification//get-verification-code"
  // （含重复斜杠），按原始抓取结果保留，未做"修正"，避免和服务端实际路由不一致。
  Future<Response> getVerifyCodeApi({required String mobile}) {
    return _run<Response>(
      () => dio.post(
        'v1/verification//get-verification-code',
        data: {'mobile': mobile},
      ),
      (resp) => resp,
    );
  }

  /// 获取邮箱验证码。
  Future<Response> getEmailVerifyCodeApi({required String email}) {
    return _run<Response>(
      () => dio.post(
        'v1/verification/get-email-verification-code',
        data: {'email': email},
      ),
      (resp) => resp,
    );
  }

  /// 获取自身用户信息。反汇编显示走 protobuf dio 实例 + GET。
  Future<UserInfoResponse> getUserInfoApi() {
    return _run<UserInfoResponse>(
      () => dioProto.get('v1/user/info'),
      (resp) => UserInfoResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 根据用户 ID 获取用户信息。对应 proto `UserGetRequest`/`UserGetResponse`。
  Future<UserGetResponse> getUserInfoById({required String userId}) {
    final request = UserGetRequest()..userId = userId;
    return _run<UserGetResponse>(
      () => _postProto('v1/user/get-user', request.writeToBuffer()),
      (resp) => UserGetResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 编辑头像。与 [editUserNicknameApi] 共用 proto `UserEditRequest`/`UserEditResponse`。
  Future<UserEditResponse> editUserAvatarApi({required String avatarUrl}) {
    final request = UserEditRequest()..avatarUrl = avatarUrl;
    return _run<UserEditResponse>(
      () => _postProto('v1/user/edit-avatar', request.writeToBuffer()),
      (resp) => UserEditResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 编辑昵称。
  Future<UserEditResponse> editUserNicknameApi({required String nickname}) {
    final request = UserEditRequest()..nickname = nickname;
    return _run<UserEditResponse>(
      () => _postProto('v1/user/edit-nickname', request.writeToBuffer()),
      (resp) => UserEditResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 用户推荐列表（首页推荐关注的用户/机器人之类）。
  // TODO(rebuild): proto 未定义对应 message，反汇编也是走 json dio 实例，使用 Map + Response。
  Future<Response> getUserRecommendApi({int page = 1, int size = 20}) {
    return _run<Response>(
      () => dio.post(
        'v1/user/recommend',
        data: {'page': page, 'size': size},
      ),
      (resp) => resp,
    );
  }

  // ---------------------------------------------------------------------
  // 好友
  // ---------------------------------------------------------------------

  /// 申请加好友 / 申请加群。
  //
  // TODO(rebuild): proto 里 `InfoAddFriendRequest` 语义是"根据群口令查群"，和这里的
  // "申请加好友/加群"不是一回事，不能硬套，反汇编也确认该接口走 json dio 实例，使用 Map +
  // Response。
  //
  // 参数设计说明（2026-12-27 补充，响应 recommend.dart 模块反馈）：
  // `v1/friend/apply` 在原始 App 里同时承担"加好友"和"申请加群"两种申请——参照
  // `FriendRequestItem`（full.proto）里 `chat_type`/`chat_id`/`sender_id`/`recv_id` 的字段组合，
  // 这里把目标统一抽象成 `chatId` + `chatType`：加好友传 `ChatType.CT_P2P` + 目标用户 ID，
  // 申请加群传 `ChatType.CT_GROUP` + 目标群 ID。调用方（例如 recommend.dart 的"申请加群"按钮）
  // 应该用这个方法发起真实请求，而不是只做本地状态+提示。
  Future<Response> applyFriendApi({
    required String chatId,
    required ChatType chatType,
    String? message,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/friend/apply',
        data: {
          'chatId': chatId,
          'chatType': chatType.value,
          if (message != null) 'message': message,
        },
      ),
      (resp) => resp,
    );
  }

  /// 删除好友。
  // TODO(rebuild): proto 未定义对应 message，使用 Map + Response。
  Future<Response> deleteFriendApi({required String userId}) {
    return _run<Response>(
      () => dio.post('v1/friend/delete-friend', data: {'userId': userId}),
      (resp) => resp,
    );
  }

  /// 通讯录列表，对应 proto `AddressBookRequest`/`AddressBookResponse`。
  Future<AddressBookResponse> addressBookListApi({String hash = ''}) {
    final request = AddressBookRequest()
      ..header = _reqHeader()
      ..hash = hash;
    return _run<AddressBookResponse>(
      () => _postProto(
        'v1/friend/address-book-list',
        request.writeToBuffer(),
      ),
      (resp) => AddressBookResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 好友/群邀请申请列表，对应 proto `FriendRequestListRequest`/`FriendRequestListResponse`。
  Future<FriendRequestListResponse> requestListApi({
    int page = 1,
    int size = 20,
  }) {
    final request = FriendRequestListRequest()
      ..pagination = (RequestPagination()
        ..page = page
        ..size = size);
    return _run<FriendRequestListResponse>(
      () => _postProto(
        'v1/friend/request-list',
        request.writeToBuffer(),
      ),
      (resp) => FriendRequestListResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 同意好友申请。
  // TODO(rebuild): proto 未定义对应 message，反汇编显示该接口走 json dio 实例，使用
  // Map + Response。
  Future<Response> agreeApplyApi({
    required int requestId,
    required bool agree,
    String? reason,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/friend/agree-apply',
        data: {
          'requestId': requestId,
          'agree': agree ? 1 : 0,
          if (reason != null) 'reason': reason,
        },
      ),
      (resp) => resp,
    );
  }

  /// 同意群聊邀请。
  // TODO(rebuild): proto 未定义对应 message，反汇编显示该接口走 json dio 实例，使用
  // Map + Response。
  Future<Response> agreeInviteApi({
    required int requestId,
    required bool agree,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/group/agree-invite',
        data: {
          'requestId': requestId,
          'agree': agree ? 1 : 0,
        },
      ),
      (resp) => resp,
    );
  }

  // ---------------------------------------------------------------------
  // 会话 / 消息
  // ---------------------------------------------------------------------

  /// 会话列表，对应 proto `ConversationListRequest`/`ConversationListResponse`。
  Future<ConversationListResponse> getConvertionList({
    String hash = '',
    int page = 1,
    int size = 20,
  }) {
    final request = ConversationListRequest()
      ..header = _reqHeader()
      ..hash = hash
      ..pagination = (RequestPagination()
        ..page = page
        ..size = size);
    return _run<ConversationListResponse>(
      () => _postProto('v1/conversation/list', request.writeToBuffer()),
      (resp) => ConversationListResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 关闭某个会话的提醒/免打扰角标（具体业务语义反汇编中为空壳调用，按路径名最小还原）。
  // TODO(rebuild): proto 未定义对应 message，反汇编显示该接口走 json dio 实例，使用
  // Map + Response。
  Future<Response> dismissNotificationApi({
    required String chatId,
    required ChatType chatType,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/conversation/dismiss-notification',
        data: {
          'chatId': chatId,
          'chatType': chatType.value,
        },
      ),
      (resp) => resp,
    );
  }

  /// 会话排序变更（置顶等）。
  // TODO(rebuild): proto 未定义对应 message，反汇编显示该接口走 json dio 实例，使用
  // Map + Response。
  Future<Response> convertionSortChange({
    required String chatId,
    required int sort,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/conversation/sort-change',
        data: {
          'chatId': chatId,
          'sort': sort,
        },
      ),
      (resp) => resp,
    );
  }

  /// 发送消息，对应 proto `MsgSendRequest`/`MsgSendResponse`。
  //
  // 版本说明（2026-12-27，1.0.12+13 对比发现）：旧版（1.0.11-）反汇编里
  // `MsgSendRequest` 构造只设置到 `instructionId` 为止（6 个字段）；新版反汇编
  // 新增了对 `parentId=()` 的调用（第 7 个字段），对应 full.proto 里本来就存在的
  // `MsgSendRequest.parent_id`（字段 8，"引用信息 ID"）—— 说明新版 App 的发送消息
  // 界面开始支持"引用/回复某条消息"。因为本方法签名一直是直接接收调用方构造好的
  // `MsgSendRequest request`（而不是在这里按参数拼字段），`parentId` 本来就是
  // `MsgSendRequest` 这个 proto 类已有的字段，调用方按需赋值即可，apis.dart 这层
  // 不需要改签名。
  Future<MsgSendResponse> sendMessage(MsgSendRequest request) {
    return _run<MsgSendResponse>(
      () => _postProto('v1/msg/send-message', request.writeToBuffer()),
      (resp) => MsgSendResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 获取消息列表，对应 proto `MsgListRequest`/`MsgListResponse`。
  Future<MsgListResponse> getMsgList({
    required String chatId,
    required ChatType chatType,
    int size = 20,
    String previousMsgId = '',
  }) {
    final request = MsgListRequest()
      ..chatId = chatId
      ..chatType = chatType
      ..size = size
      ..previousMsgId = previousMsgId;
    return _run<MsgListResponse>(
      () => _postProto('v1/msg/list-message', request.writeToBuffer()),
      (resp) => MsgListResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 撤回消息，对应 proto `RecallMsg`。接口命名沿用反汇编中的拼写（`reacllMsgList`）。
  Future<ThinResponse> reacllMsgList({
    required List<String> msgId,
    required String chatId,
    required ChatType chatType,
  }) {
    final request = RecallMsg()
      ..msgId.addAll(msgId)
      ..chatId = chatId
      ..chatType = chatType;
    return _run<ThinResponse>(
      () => _postProto('v1/msg/recall-msg', request.writeToBuffer()),
      (resp) => ThinResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 获取私聊/群聊机器人指令列表，对应 proto
  /// `GetBotInstructionRequest`/`GetBotInstructionResponse`。
  Future<GetBotInstructionResponse> getInstructionList({required String botId}) {
    final request = GetBotInstructionRequest()..botId = botId;
    return _run<GetBotInstructionResponse>(
      () => _postProto('v1/instruction/list', request.writeToBuffer()),
      (resp) => GetBotInstructionResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 聊天内容搜索。
  // TODO(rebuild): proto 未定义对应 message，反汇编显示该接口走 json dio 实例，使用
  // Map + Response。
  Future<Response> chatSearchApi({
    required String keyword,
    int page = 1,
    int size = 20,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/search/chat-search',
        data: {
          'keyword': keyword,
          'page': page,
          'size': size,
        },
      ),
      (resp) => resp,
    );
  }

  // ---------------------------------------------------------------------
  // 机器人
  // ---------------------------------------------------------------------

  /// 创建机器人，对应 proto `CreateBotRequest`/`CreateBotResponse`。
  Future<CreateBotResponse> createBotApi({
    required String name,
    required String introduction,
    String avatarUrl = '',
    bool private = false,
  }) {
    final request = CreateBotRequest()
      ..name = name
      ..introduction = introduction
      ..avatarUrl = avatarUrl
      ..private = private;
    return _run<CreateBotResponse>(
      () => _postProto('v1/bot/create-bot', request.writeToBuffer()),
      (resp) => CreateBotResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 获取机器人信息，对应 proto `BotInfoRequest`/`BotInfoResponse`。
  Future<BotInfoResponse> getBotInfo({required String id}) {
    final request = BotInfoRequest()..id = id;
    return _run<BotInfoResponse>(
      () => _postProto('v1/bot/bot-info', request.writeToBuffer()),
      (resp) => BotInfoResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 编辑机器人信息。
  // TODO(rebuild): proto 中没有专门的 EditBot Request/Response message（只有
  // CreateBotRequest/CreateBotResponse，字段里也没有 id），反汇编虽然该接口走 protobuf dio
  // 实例，但在"禁止硬凑不存在的 proto 类型"的约定下，这里改用 json dio 实例 + Map 请求体，
  // 是和反汇编痕迹不一致的主动决定，请其他模块注意：如果后续补充了专门的 proto message，
  // 这里要切回 protobuf 调用。
  Future<Response> editBotApi({
    required String id,
    String? name,
    String? introduction,
    String? avatarUrl,
    bool? private,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/bot/edit-bot',
        data: {
          'id': id,
          if (name != null) 'name': name,
          if (introduction != null) 'introduction': introduction,
          if (avatarUrl != null) 'avatarUrl': avatarUrl,
          if (private != null) 'private': private,
        },
      ),
      (resp) => resp,
    );
  }

  /// 停用/恢复机器人。
  Future<ThinResponse> stopBotApi({
    required String id,
    bool isStop = true,
  }) {
    final botStopRequest = BotStopRequest()
      ..botId = id
      ..isStop = isStop ? Int64(1) : Int64(0);
    return _run<ThinResponse>(
      () => _postProto('v1/bot/stop-bot', botStopRequest.writeToBuffer()),
      (resp) => ThinResponse.fromBuffer(_bytes(resp)),
    );
  }

  // ---------------------------------------------------------------------
  // 群聊
  // ---------------------------------------------------------------------

  /// 创建群聊，对应 proto `CreateGroupRequest`/`CreateGroupResponse`。
  Future<CreateGroupResponse> createGroupApi({
    required String name,
    String introduction = '',
    String avatarUrl = '',
  }) {
    final request = CreateGroupRequest()
      ..name = name
      ..introduction = introduction
      ..avatarUrl = avatarUrl;
    return _run<CreateGroupResponse>(
      () => _postProto('v1/group/create-group', request.writeToBuffer()),
      (resp) => CreateGroupResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 编辑群聊信息，对应 proto `GroupEditRequest`。
  // TODO(rebuild): proto 未定义专门的 GroupEditResponse，这里用通用的 `ThinResponse`
  // （只含 ResponseHeader）承接返回，若后续发现服务端实际返回了更多字段，需要调整。
  Future<ThinResponse> editGroupApi({
    required String chatId,
    String? name,
    String? introduction,
    String? avatarUrl,
    bool? alwaysAgree,
    bool? readHistory,
    String? category,
    int? categoryId,
    bool? private,
    bool? hideMember,
    bool? blockFriends,
  }) {
    final request = GroupEditRequest()..chatId = chatId;
    if (name != null) request.name = name;
    if (introduction != null) request.introduction = introduction;
    if (avatarUrl != null) request.avatarUrl = avatarUrl;
    if (alwaysAgree != null) {
      request.alwaysAgree = Int64(alwaysAgree ? 1 : 0);
    }
    if (readHistory != null) {
      request.readHistory = Int64(readHistory ? 1 : 0);
    }
    if (category != null) request.category = category;
    if (categoryId != null) request.categoryId = Int64(categoryId);
    if (private != null) request.private = private ? 1 : 0;
    if (hideMember != null) {
      request.hideMember = Int64(hideMember ? 1 : 0);
    }
    if (blockFriends != null) {
      request.blockFriends = Int64(blockFriends ? 1 : 0);
    }
    return _run<ThinResponse>(
      () => _postProto('v1/group/edit-group', request.writeToBuffer()),
      (resp) => ThinResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 获取群聊信息，对应 proto `GroupInfoRequest`/`GroupInfoResponse`。
  Future<GroupInfoResponse> getGroupInfoApi({required String groupId}) {
    final request = GroupInfoRequest()..groupId = groupId;
    return _run<GroupInfoResponse>(
      () => _postProto('v1/group/info', request.writeToBuffer()),
      (resp) => GroupInfoResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 解散/退出群聊。1.0.12+13 新增接口，对应反汇编 `NetDio::dissmissGroupApi`
  /// （方法名里的 "dissmiss" 拼写错误是反汇编符号表里确认的原始方法名，这里
  /// 原样保留，不是我们手误）：复用 `GroupInfoRequest`（只用到它的 `groupId`
  /// 字段）发到 `v1/group/dismiss-group`（这个路径拼写是对的），走 protobuf
  /// 响应解析成 `ThinResponse`。群主调用时是"解散"、普通成员调用时是"退出"，
  /// 接口本身不区分，由调用方按当前用户是否群主决定展示文案。
  Future<ThinResponse> dissmissGroupApi({required String groupId}) {
    final request = GroupInfoRequest()..groupId = groupId;
    return _run<ThinResponse>(
      () =>
          _postProto('v1/group/dismiss-group', request.writeToBuffer()),
      (resp) => ThinResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 获取群成员列表，对应 proto `GroupMemberListRequest`/`GroupMemberListResponse`。
  Future<GroupMemberListResponse> getGroupMemberListApi({
    required String groupId,
    String memberName = '',
    int page = 1,
    int size = 20,
  }) {
    final request = GroupMemberListRequest()
      ..groupId = groupId
      ..memberName = memberName
      ..pagination = (RequestPagination()
        ..page = page
        ..size = size);
    return _run<GroupMemberListResponse>(
      () => _postProto('v1/group/list-member', request.writeToBuffer()),
      (resp) => GroupMemberListResponse.fromBuffer(_bytes(resp)),
    );
  }

  // ---------------------------------------------------------------------
  // 杂项：七牛上传 token / 版本检查 / 配置下发
  // ---------------------------------------------------------------------

  /// 获取七牛上传 token。反汇编显示走 json dio 实例 + GET。
  // TODO(rebuild): proto 未定义对应 message，使用 Map + Response。
  Future<Response> getQiniuTokenApi({Map<String, dynamic>? query}) {
    return _run<Response>(
      () => dio.get('v1/misc/qiniu-token', queryParameters: query),
      (resp) => resp,
    );
  }

  /// 获取勋章列表。1.0.12+13 新增接口，对应反汇编 `NetDio::getMedalList`。
  /// 路径 `v1/user/medal`，走 protobuf 实例，构造一个空的 `MedalListRequest()`
  /// （反汇编里该方法不接收任何外部参数，构造函数体内也只是 new 了一个默认的
  /// `MedalListRequest`，没有往里塞任何字段），响应用 proto-rebuild 新建的
  /// `MedalListResponse`（`lib/proto/medal.pb.dart`，这个消息 full.proto 正文里
  /// 没有，是按新版反汇编单独重建的）。
  Future<MedalListResponse> getMedalList() {
    final request = MedalListRequest();
    return _run<MedalListResponse>(
      () => _postProto('v1/user/medal', request.writeToBuffer()),
      (resp) => MedalListResponse.fromBuffer(_bytes(resp)),
    );
  }

  /// 检查新版本。
  // TODO(rebuild): proto 未定义对应 message，使用 Map + Response。
  Future<Response> checkNewVersion({
    required String platform,
    required String versionCode,
  }) {
    return _run<Response>(
      () => dio.post(
        'v1/check/check-version',
        data: {
          'platform': platform,
          'versionCode': versionCode,
        },
      ),
      (resp) => resp,
    );
  }

  /// 获取远程配置下发（例如域名分流/开关配置）。反汇编显示走 json dio 实例 + GET。
  // TODO(rebuild): proto 未定义对应 message，使用 Map + Response。
  Future<Response> getUrlConfigureApi({Map<String, dynamic>? query}) {
    return _run<Response>(
      () => dio.get('v1/misc/configure-distribution', queryParameters: query),
      (resp) => resp,
    );
  }
}
