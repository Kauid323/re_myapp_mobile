// lib/proto/common/common.pbenum.dart -- all enums shared across yh.full.proto
// Hand-written to be semantically equivalent to full.proto, using package:protobuf's
// GeneratedMessage API directly (protoc is not available in this environment).
// Field-level /// comments are carried over verbatim from the matching `//` comment
// in full.proto so the original field semantics stay documented.

import 'package:protobuf/protobuf.dart';

/// 会话类型
class ChatType extends ProtobufEnum {
  static const ChatType CT_UNKNOWN = ChatType._(0, 'CT_UNKNOWN');
  static const ChatType CT_P2P = ChatType._(1, 'CT_P2P');
  static const ChatType CT_GROUP = ChatType._(2, 'CT_GROUP');
  static const ChatType CT_BOT = ChatType._(3, 'CT_BOT');

  static const List<ChatType> values = <ChatType>[
    CT_UNKNOWN,
    CT_P2P,
    CT_GROUP,
    CT_BOT,
  ];

  static final Map<int, ChatType> _byValue = ProtobufEnum.initByValue(values);
  static ChatType? valueOf(int value) => _byValue[value];

  const ChatType._(int v, String n) : super(v, n);
}

/// 用户关系
class UserRelation extends ProtobufEnum {
  static const UserRelation UR_STRANGER = UserRelation._(0, 'UR_STRANGER');
  static const UserRelation UR_FRIEND = UserRelation._(1, 'UR_FRIEND');

  static const List<UserRelation> values = <UserRelation>[
    UR_STRANGER,
    UR_FRIEND,
  ];

  static final Map<int, UserRelation> _byValue = ProtobufEnum.initByValue(values);
  static UserRelation? valueOf(int value) => _byValue[value];

  const UserRelation._(int v, String n) : super(v, n);
}

/// 机器人类型
class BotType extends ProtobufEnum {
  static const BotType BOT_TYPE_NORMAL = BotType._(0, 'BOT_TYPE_NORMAL');
  /// 系统通知 Bot 不允许邀请进群
  static const BotType BOT_TYPE_NOTICE = BotType._(1, 'BOT_TYPE_NOTICE');

  static const List<BotType> values = <BotType>[
    BOT_TYPE_NORMAL,
    BOT_TYPE_NOTICE,
  ];

  static final Map<int, BotType> _byValue = ProtobufEnum.initByValue(values);
  static BotType? valueOf(int value) => _byValue[value];

  const BotType._(int v, String n) : super(v, n);
}

/// 内容类型
class ContentType extends ProtobufEnum {
  static const ContentType CONTENT_TYPE_UNKNOWN = ContentType._(0, 'CONTENT_TYPE_UNKNOWN');
  static const ContentType CONTENT_TYPE_TEXT = ContentType._(1, 'CONTENT_TYPE_TEXT');
  static const ContentType CONTENT_TYPE_IMAGE = ContentType._(2, 'CONTENT_TYPE_IMAGE');
  static const ContentType CONTENT_TYPE_MARKDOWN = ContentType._(3, 'CONTENT_TYPE_MARKDOWN');
  static const ContentType CONTENT_TYPE_FILE = ContentType._(4, 'CONTENT_TYPE_FILE');
  /// 表单
  static const ContentType CONTENT_TYPE_FORM = ContentType._(5, 'CONTENT_TYPE_FORM');
  static const ContentType CONTENT_TYPE_POST = ContentType._(6, 'CONTENT_TYPE_POST');
  /// 表情
  static const ContentType CONTENT_TYPE_EXPRESSION = ContentType._(7, 'CONTENT_TYPE_EXPRESSION');
  static const ContentType CONTENT_TYPE_HTML = ContentType._(8, 'CONTENT_TYPE_HTML');
  /// 就是设置管理员/上传群文件的那个 tip
  static const ContentType CONTENT_TYPE_TIP = ContentType._(9, 'CONTENT_TYPE_TIP');
  static const ContentType CONTENT_TYPE_VIDEO = ContentType._(10, 'CONTENT_TYPE_VIDEO');
  /// 语音
  static const ContentType CONTENT_TYPE_AUDIO = ContentType._(11, 'CONTENT_TYPE_AUDIO');
  static const ContentType CONTENT_TYPE_LIVE_VIDEO = ContentType._(12, 'CONTENT_TYPE_LIVE_VIDEO');
  /// 语音电话
  static const ContentType CONTENT_TYPE_LIVE_AUDIO = ContentType._(13, 'CONTENT_TYPE_LIVE_AUDIO');
  static const ContentType CONTENT_TYPE_A2UI = ContentType._(14, 'CONTENT_TYPE_A2UI');

  static const List<ContentType> values = <ContentType>[
    CONTENT_TYPE_UNKNOWN,
    CONTENT_TYPE_TEXT,
    CONTENT_TYPE_IMAGE,
    CONTENT_TYPE_MARKDOWN,
    CONTENT_TYPE_FILE,
    CONTENT_TYPE_FORM,
    CONTENT_TYPE_POST,
    CONTENT_TYPE_EXPRESSION,
    CONTENT_TYPE_HTML,
    CONTENT_TYPE_TIP,
    CONTENT_TYPE_VIDEO,
    CONTENT_TYPE_AUDIO,
    CONTENT_TYPE_LIVE_VIDEO,
    CONTENT_TYPE_LIVE_AUDIO,
    CONTENT_TYPE_A2UI,
  ];

  static final Map<int, ContentType> _byValue = ProtobufEnum.initByValue(values);
  static ContentType? valueOf(int value) => _byValue[value];

  const ContentType._(int v, String n) : super(v, n);
}

/// 状态码
class CodeStatus extends ProtobufEnum {
  static const CodeStatus CS_UNKNOWN = CodeStatus._(0, 'CS_UNKNOWN');
  static const CodeStatus CS_SUCCESS = CodeStatus._(1, 'CS_SUCCESS');
  static const CodeStatus CS_NOT_LOGIN = CodeStatus._(2, 'CS_NOT_LOGIN');
  static const CodeStatus CS_NO_PERMISSION = CodeStatus._(3, 'CS_NO_PERMISSION');
  static const CodeStatus CS_NETWORK_ERROR = CodeStatus._(4, 'CS_NETWORK_ERROR');
  static const CodeStatus CS_PARAMS_ERROR = CodeStatus._(1100, 'CS_PARAMS_ERROR');
  static const CodeStatus CS_BOT_NOT_FOUND = CodeStatus._(4401, 'CS_BOT_NOT_FOUND');
  static const CodeStatus CS_USER_NOT_FOUND = CodeStatus._(4402, 'CS_USER_NOT_FOUND');
  static const CodeStatus CS_GROUP_NOT_FOUND = CodeStatus._(4403, 'CS_GROUP_NOT_FOUND');
  static const CodeStatus CS_NOT_FRIENDS = CodeStatus._(4404, 'CS_NOT_FRIENDS');
  static const CodeStatus CS_INTERNAL_ERROR = CodeStatus._(5500, 'CS_INTERNAL_ERROR');
  static const CodeStatus CS_CHAT_BAN = CodeStatus._(7100, 'CS_CHAT_BAN');
  static const CodeStatus CS_USER_BAN = CodeStatus._(7200, 'CS_USER_BAN');
  static const CodeStatus CS_MESSAGE_NOT_FOUND = CodeStatus._(8100, 'CS_MESSAGE_NOT_FOUND');

  static const List<CodeStatus> values = <CodeStatus>[
    CS_UNKNOWN,
    CS_SUCCESS,
    CS_NOT_LOGIN,
    CS_NO_PERMISSION,
    CS_NETWORK_ERROR,
    CS_PARAMS_ERROR,
    CS_BOT_NOT_FOUND,
    CS_USER_NOT_FOUND,
    CS_GROUP_NOT_FOUND,
    CS_NOT_FRIENDS,
    CS_INTERNAL_ERROR,
    CS_CHAT_BAN,
    CS_USER_BAN,
    CS_MESSAGE_NOT_FOUND,
  ];

  static final Map<int, CodeStatus> _byValue = ProtobufEnum.initByValue(values);
  static CodeStatus? valueOf(int value) => _byValue[value];

  const CodeStatus._(int v, String n) : super(v, n);
}

/// Bot 看板内容类型
class BotBoardContentType extends ProtobufEnum {
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_UNKNOWN = BotBoardContentType._(0, 'BOT_BOARD_CONTENT_TYPE_UNKNOWN');
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_TEXT = BotBoardContentType._(1, 'BOT_BOARD_CONTENT_TYPE_TEXT');
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_MARKDOWN = BotBoardContentType._(2, 'BOT_BOARD_CONTENT_TYPE_MARKDOWN');
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_HTML = BotBoardContentType._(3, 'BOT_BOARD_CONTENT_TYPE_HTML');
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_CUSTOM = BotBoardContentType._(4, 'BOT_BOARD_CONTENT_TYPE_CUSTOM');
  static const BotBoardContentType BOT_BOARD_CONTENT_TYPE_OTHER = BotBoardContentType._(9, 'BOT_BOARD_CONTENT_TYPE_OTHER');

  static const List<BotBoardContentType> values = <BotBoardContentType>[
    BOT_BOARD_CONTENT_TYPE_UNKNOWN,
    BOT_BOARD_CONTENT_TYPE_TEXT,
    BOT_BOARD_CONTENT_TYPE_MARKDOWN,
    BOT_BOARD_CONTENT_TYPE_HTML,
    BOT_BOARD_CONTENT_TYPE_CUSTOM,
    BOT_BOARD_CONTENT_TYPE_OTHER,
  ];

  static final Map<int, BotBoardContentType> _byValue = ProtobufEnum.initByValue(values);
  static BotBoardContentType? valueOf(int value) => _byValue[value];

  const BotBoardContentType._(int v, String n) : super(v, n);
}

/// 发送者类型
class SenderType extends ProtobufEnum {
  static const SenderType SENDER_TYPE_UNKNOWN = SenderType._(0, 'SENDER_TYPE_UNKNOWN');
  static const SenderType SENDER_TYPE_USER = SenderType._(1, 'SENDER_TYPE_USER');
  static const SenderType SENDER_TYPE_SYSTEM = SenderType._(2, 'SENDER_TYPE_SYSTEM');
  static const SenderType SENDER_TYPE_BOT = SenderType._(3, 'SENDER_TYPE_BOT');

  static const List<SenderType> values = <SenderType>[
    SENDER_TYPE_UNKNOWN,
    SENDER_TYPE_USER,
    SENDER_TYPE_SYSTEM,
    SENDER_TYPE_BOT,
  ];

  static final Map<int, SenderType> _byValue = ProtobufEnum.initByValue(values);
  static SenderType? valueOf(int value) => _byValue[value];

  const SenderType._(int v, String n) : super(v, n);
}
