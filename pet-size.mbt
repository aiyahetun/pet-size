/// Pet clothing size & pattern-dimension calculator.
/// Inputs are body measurements in centimetres: neck, chest, back length.

///|
/// Garment type determines wearing ease added to chest circumference.
pub(all) enum Garment {
  Vest
  Hoodie
  Raincoat
}

///|
/// Body measurements in cm.
pub(all) struct Measurements {
  neck : Double
  chest : Double
  back : Double
}

///|
/// Computed flat-pattern dimensions in cm.
pub(all) struct PatternDims {
  size_label : String
  chest_width : Double
  neck_opening : Double
  back_length : Double
  belly_length : Double
  fabric_length : Double
  ease : Double
}

///|
/// Wearing ease (cm) per garment type.
pub fn ease_of(g : Garment) -> Double {
  match g {
    Vest => 4.0
    Hoodie => 6.0
    Raincoat => 8.0
  }
}

///|
/// Validate measurements are plausible for dogs.
pub fn validate(m : Measurements) -> Bool {
  m.neck >= 10.0 &&
  m.neck <= 90.0 &&
  m.chest >= 15.0 &&
  m.chest <= 130.0 &&
  m.back >= 10.0 &&
  m.back <= 110.0 &&
  m.chest >= m.neck
}

///|
/// Size label from chest circumference (cm).
pub fn size_label(chest : Double) -> String {
  if chest < 30.0 {
    "XS"
  } else if chest < 40.0 {
    "S"
  } else if chest < 52.0 {
    "M"
  } else if chest < 66.0 {
    "L"
  } else if chest < 82.0 {
    "XL"
  } else {
    "XXL"
  }
}

///|
/// Round to 1 decimal place.
pub fn round1(x : Double) -> Double {
  (x * 10.0).round() / 10.0
}

///|
/// Compute pattern dimensions. None for implausible measurements.
pub fn pattern_dims(m : Measurements, g : Garment) -> PatternDims? {
  if !validate(m) {
    return None
  }
  let ease = ease_of(g)
  let chest_width = (m.chest + ease) / 2.0
  let neck_opening = m.neck + ease * 0.5
  let belly_length = m.back * 0.72
  let raw_fabric = m.back * 2.0 + 10.0
  let fabric_length = (raw_fabric / 5.0).ceil() * 5.0
  Some({
    size_label: size_label(m.chest),
    chest_width: round1(chest_width),
    neck_opening: round1(neck_opening),
    back_length: round1(m.back),
    belly_length: round1(belly_length),
    fabric_length,
    ease,
  })
}

///|
/// One row of a standard size chart.
pub(all) struct SizeRow {
  label : String
  chest_min : Double
  chest_max : Double
  back_min : Double
  back_max : Double
}

///|
/// Standard size chart rows XS..XXL.
pub fn size_chart() -> Array[SizeRow] {
  [
    {
      label: "XS",
      chest_min: 20.0,
      chest_max: 30.0,
      back_min: 18.0,
      back_max: 24.0,
    },
    {
      label: "S",
      chest_min: 30.0,
      chest_max: 40.0,
      back_min: 24.0,
      back_max: 30.0,
    },
    {
      label: "M",
      chest_min: 40.0,
      chest_max: 52.0,
      back_min: 30.0,
      back_max: 38.0,
    },
    {
      label: "L",
      chest_min: 52.0,
      chest_max: 66.0,
      back_min: 38.0,
      back_max: 46.0,
    },
    {
      label: "XL",
      chest_min: 66.0,
      chest_max: 82.0,
      back_min: 46.0,
      back_max: 56.0,
    },
    {
      label: "XXL",
      chest_min: 82.0,
      chest_max: 100.0,
      back_min: 56.0,
      back_max: 68.0,
    },
  ]
}

///|
/// Render size chart as Markdown table for shop listings.
pub fn size_chart_markdown() -> String {
  let mut out = "| 尺码 | 胸围(cm) | 背长(cm) |\n|---|---|---|\n"
  for row in size_chart() {
    out = out +
      "| \{row.label} | \{row.chest_min}-\{row.chest_max} | \{row.back_min}-\{row.back_max} |\n"
  }
  out
}

///|
/// Human-readable report for one dog.
pub fn report(m : Measurements, g : Garment) -> String {
  match pattern_dims(m, g) {
    None =>
      "测量数据不合理：请检查颈围/胸围/背长（cm），胸围应不小于颈围。"
    Some(d) =>
      "推荐尺码: \{d.size_label}\n" +
      "放量: \{d.ease} cm\n" +
      "纸样胸宽(半围): \{d.chest_width} cm\n" +
      "领口围: \{d.neck_opening} cm\n" +
      "背长: \{d.back_length} cm\n" +
      "腹长: \{d.belly_length} cm\n" +
      "建议备布长度: \{d.fabric_length} cm"
  }
}
