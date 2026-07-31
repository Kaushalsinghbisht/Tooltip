class TooltipCampaign {
  final String campaignType;
  final TooltipDetails details;
  final bool displayTrigger;
  final String id;
  final String screen;
  final String triggerEvent;

  TooltipCampaign({
    required this.campaignType,
    required this.details,
    required this.displayTrigger,
    required this.id,
    required this.screen,
    required this.triggerEvent,
  });

  factory TooltipCampaign.fromJson(Map<String, dynamic> json) {
    return TooltipCampaign(
      campaignType: json['campaign_type'] ?? '',
      details: TooltipDetails.fromJson(json['details'] ?? {}),
      displayTrigger: json['display_trigger'] ?? false,
      id: json['id'] ?? '',
      screen: json['screen'] ?? '',
      triggerEvent: json['trigger_event'] ?? '',
    );
  }
}

class TooltipDetails {
  final List<TooltipStep> tooltips;

  TooltipDetails({required this.tooltips});

  factory TooltipDetails.fromJson(Map<String, dynamic> json) {
    var list = (json['tooltips'] as List<dynamic>? ?? [])
        .map((e) => TooltipStep.fromJson(e))
        .toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return TooltipDetails(tooltips: list);
  }
}

class TooltipStep {
  final String id;
  final String? arrowPosition;
  final String clickAction;
  final String ctaText;
  final bool enableBackdrop;
  final String eventName;
  final String link;
  final int order;
  final String position;
  final TooltipStyling styling;
  final String subtitleText;
  final String target;
  final String titleText;
  final String? url;

  TooltipStep({
    required this.id,
    this.arrowPosition,
    required this.clickAction,
    required this.ctaText,
    required this.enableBackdrop,
    required this.eventName,
    required this.link,
    required this.order,
    required this.position,
    required this.styling,
    required this.subtitleText,
    required this.target,
    required this.titleText,
    this.url,
  });

  factory TooltipStep.fromJson(Map<String, dynamic> json) {
    return TooltipStep(
      id: json['_id'] ?? '',
      arrowPosition: json['arrowPosition'],
      clickAction: json['clickAction'] ?? 'nextStep',
      ctaText: json['ctaText'] ?? '',
      enableBackdrop: json['enableBackdrop'] ?? true,
      eventName: json['eventName'] ?? '',
      link: json['link'] ?? '',
      order: json['order'] ?? 0,
      position: json['position'] ?? '',
      styling: TooltipStyling.fromJson(json['styling'] ?? {}),
      subtitleText: json['subtitleText'] ?? '',
      target: json['target'] ?? '',
      titleText: json['titleText'] ?? '',
      url: json['url'],
    );
  }
}

class TooltipStyling {
  final Appearance appearance;
  final CtaStyle cta;
  final TextStyleConfig subTitle;
  final TextStyleConfig title;

  TooltipStyling({
    required this.appearance,
    required this.cta,
    required this.subTitle,
    required this.title,
  });

  factory TooltipStyling.fromJson(Map<String, dynamic> json) {
    return TooltipStyling(
      appearance: Appearance.fromJson(json['appearance'] ?? {}),
      cta: CtaStyle.fromJson(json['cta'] ?? {}),
      subTitle: TextStyleConfig.fromJson(json['subTitle'] ?? {}),
      title: TextStyleConfig.fromJson(json['title'] ?? {}),
    );
  }
}

class Appearance {
  final ArrowStyle arrowStyle;
  final int backdropOpacity;
  final ColorsConfig colors;
  final CornerRadiusConfig cornerRadius;
  final HighlightConfig highlight;
  final PaddingConfig padding;
  final double? width;

  Appearance({
    required this.arrowStyle,
    required this.backdropOpacity,
    required this.colors,
    required this.cornerRadius,
    required this.highlight,
    required this.padding,
    this.width,
  });

  factory Appearance.fromJson(Map<String, dynamic> json) {
    return Appearance(
      arrowStyle: ArrowStyle.fromJson(json['arrowStyle'] ?? {}),
      backdropOpacity: json['backdropOpacity'] ?? 60,
      colors: ColorsConfig.fromJson(json['colors'] ?? {}),
      cornerRadius: CornerRadiusConfig.fromJson(json['cornerRadius'] ?? {}),
      highlight: HighlightConfig.fromJson(json['highlight'] ?? {}),
      padding: PaddingConfig.fromJson(json['padding'] ?? {}),
      width: (json['width'] != null) ? (json['width'] as num).toDouble() : null,
    );
  }
}

class ArrowStyle {
  final double height;
  final double width;
  ArrowStyle({required this.height, required this.width});
  factory ArrowStyle.fromJson(Map<String, dynamic> json) {
    return ArrowStyle(
      height: (json['height'] ?? 12).toDouble(),
      width: (json['width'] ?? 6).toDouble(),
    );
  }
}

class ColorsConfig {
  final String arrow;
  final String backdrop;
  final String tooltip;
  ColorsConfig({required this.arrow, required this.backdrop, required this.tooltip});
  factory ColorsConfig.fromJson(Map<String, dynamic> json) {
    return ColorsConfig(
      arrow: json['arrow'] ?? '#fe6b35',
      backdrop: json['backdrop'] ?? '#000000',
      tooltip: json['tooltip'] ?? '#0000ff',
    );
  }
}

class CornerRadiusConfig {
  final double bottomLeft;
  final double bottomRight;
  final double topLeft;
  final double topRight;
  CornerRadiusConfig({
    required this.bottomLeft,
    required this.bottomRight,
    required this.topLeft,
    required this.topRight,
  });
  factory CornerRadiusConfig.fromJson(Map<String, dynamic> json) {
    return CornerRadiusConfig(
      bottomLeft: (json['bottomLeft'] ?? 12).toDouble(),
      bottomRight: (json['bottomRight'] ?? 12).toDouble(),
      topLeft: (json['topLeft'] ?? 12).toDouble(),
      topRight: (json['topRight'] ?? 12).toDouble(),
    );
  }
}

class HighlightConfig {
  final double padding;
  final double radius;
  HighlightConfig({required this.padding, required this.radius});
  factory HighlightConfig.fromJson(Map<String, dynamic> json) {
    return HighlightConfig(
      padding: (json['padding'] ?? 4).toDouble(),
      radius: (json['radius'] ?? 12).toDouble(),
    );
  }
}

class PaddingConfig {
  final double bottom;
  final double left;
  final double right;
  final double top;
  PaddingConfig({
    required this.bottom,
    required this.left,
    required this.right,
    required this.top,
  });
  factory PaddingConfig.fromJson(Map<String, dynamic> json) {
    return PaddingConfig(
      bottom: (json['bottom'] ?? 8).toDouble(),
      left: (json['left'] ?? 8).toDouble(),
      right: (json['right'] ?? 8).toDouble(),
      top: (json['top'] ?? 8).toDouble(),
    );
  }
}

class CtaStyle {
  final CtaContainer container;
  final CornerRadiusConfig cornerRadius;
  final PaddingConfig margin;
  final CtaText text;

  CtaStyle({
    required this.container,
    required this.cornerRadius,
    required this.margin,
    required this.text,
  });

  factory CtaStyle.fromJson(Map<String, dynamic> json) {
    return CtaStyle(
      container: CtaContainer.fromJson(json['container'] ?? {}),
      cornerRadius: CornerRadiusConfig.fromJson(json['cornerRadius'] ?? {}),
      margin: PaddingConfig.fromJson(json['margin'] ?? {}),
      text: CtaText.fromJson(json['text'] ?? {}),
    );
  }
}

class CtaContainer {
  final String alignment;
  final String backgroundColor;
  final String borderColor;
  final double borderWidth;
  final bool ctaFullWidth;
  final double ctaWidth;
  final double height;

  CtaContainer({
    required this.alignment,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.ctaFullWidth,
    required this.ctaWidth,
    required this.height,
  });

  factory CtaContainer.fromJson(Map<String, dynamic> json) {
    return CtaContainer(
      alignment: json['alignment'] ?? 'center',
      backgroundColor: json['backgroundColor'] ?? '#f7921c',
      borderColor: json['borderColor'] ?? '#fe6b35',
      borderWidth: (json['borderWidth'] ?? 2).toDouble(),
      ctaFullWidth: json['ctaFullWidth'] ?? false,
      ctaWidth: (json['ctaWidth'] ?? 120).toDouble(),
      height: (json['height'] ?? 50).toDouble(),
    );
  }
}

class CtaText {
  final String color;
  final String fontFamily;
  final double fontSize;
  CtaText({required this.color, required this.fontFamily, required this.fontSize});
  factory CtaText.fromJson(Map<String, dynamic> json) {
    return CtaText(
      color: json['color'] ?? '#ffffff',
      fontFamily: json['fontFamily'] ?? 'Arial',
      fontSize: (json['fontSize'] ?? 14).toDouble(),
    );
  }
}

class TextStyleConfig {
  final String color;
  final String fontFamily;
  final double fontSize;
  final PaddingConfig margin;
  final String textAlign;

  TextStyleConfig({
    required this.color,
    required this.fontFamily,
    required this.fontSize,
    required this.margin,
    required this.textAlign,
  });

  factory TextStyleConfig.fromJson(Map<String, dynamic> json) {
    return TextStyleConfig(
      color: json['color'] ?? '#ffffff',
      fontFamily: json['fontFamily'] ?? 'Arial',
      fontSize: (json['fontSize'] ?? 14).toDouble(),
      margin: PaddingConfig.fromJson(json['margin'] ?? {}),
      textAlign: json['textAlign'] ?? 'left',
    );
  }
}