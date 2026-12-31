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
  piece_count : Int32
  sleeve_length : Double
  hood_depth : Double
  armhole_depth : Double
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
/// Number of cut pieces (pairs counted individually) per garment type.
/// Vest: back + belly + neck rib + 2 armhole ribs = 5.
/// Hoodie: back + belly + 2 hood panels + 2 sleeves + 2 cuffs + hem rib = 9.
/// Raincoat: back + belly + 2 hood panels + 2 sleeves + belly strap = 7.
pub fn piece_count_of(g : Garment) -> Int32 {
  match g {
    Vest => 5
    Hoodie => 9
    Raincoat => 7
  }
}

///|
/// Back coverage ratio: a vest stops short of the tail base, a hoodie
/// covers the full back, a raincoat extends past it for rain shedding.
pub fn coverage_of(g : Garment) -> Double {
  match g {
    Vest => 0.92
    Hoodie => 1.0
    Raincoat => 1.08
  }
}

///|
/// Belly panel length as a ratio of back length, per garment type.
pub fn belly_ratio_of(g : Garment) -> Double {
  match g {
    Vest => 0.62
    Hoodie => 0.72
    Raincoat => 0.78
  }
}

///|
/// Return a human-readable reason when measurements are implausible,
/// or None when they pass. Checks, in order: non-finite / non-positive
/// values, per-field plausible ranges for dogs, chest smaller than neck
/// (usually swapped or mis-measured), and an extreme back-to-chest ratio
/// (usually a unit mix-up, e.g. inches entered as centimetres).
/// The ratio bounds are deliberately wide (0.35..1.4): bulldogs sit near
/// 0.54 and long-bodied breeds below 0.8, so only gross errors trip it.
pub fn validation_error(m : Measurements) -> String? {
  if m.neck != m.neck || m.chest != m.chest || m.back != m.back {
    return Some("测量数据包含非数值（NaN），请重新量体。")
  }
  if m.neck <= 0.0 {
    return Some("颈围必须大于 0 cm，当前为 \{m.neck} cm。")
  }
  if m.chest <= 0.0 {
    return Some("胸围必须大于 0 cm，当前为 \{m.chest} cm。")
  }
  if m.back <= 0.0 {
    return Some("背长必须大于 0 cm，当前为 \{m.back} cm。")
  }
  if m.neck < 10.0 || m.neck > 90.0 {
    return Some(
      "颈围 \{m.neck} cm 超出合理范围（10–90 cm），请检查单位是否为 cm。",
    )
  }
  if m.chest < 15.0 || m.chest > 130.0 {
    return Some(
      "胸围 \{m.chest} cm 超出合理范围（15–130 cm），请检查单位是否为 cm。",
    )
  }
  if m.back < 10.0 || m.back > 110.0 {
    return Some(
      "背长 \{m.back} cm 超出合理范围（10–110 cm），请检查单位是否为 cm。",
    )
  }
  if m.chest < m.neck {
    return Some(
      "胸围（\{m.chest} cm）小于颈围（\{m.neck} cm），可能量反或填反了，请重新量体。",
    )
  }
  let ratio = m.back / m.chest
  if ratio < 0.35 || ratio > 1.4 {
    return Some(
      "背长/胸围比例异常（背长 \{m.back} cm / 胸围 \{m.chest} cm），可能混用了英寸与厘米，请重新量体。",
    )
  }
  None
}

///|
/// Validate measurements are plausible for dogs.
pub fn validate(m : Measurements) -> Bool {
  validation_error(m) is None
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
  let back_length = m.back * coverage_of(g)
  let belly_length = m.back * belly_ratio_of(g)
  // Sleeves and hood exist only on hoodie / raincoat; a vest is sleeveless.
  let sleeve_length = match g {
    Vest => 0.0
    Hoodie => m.back * 0.34
    Raincoat => m.back * 0.30
  }
  let hood_depth = match g {
    Vest => 0.0
    Hoodie => m.neck * 0.55
    Raincoat => m.neck * 0.48
  }
  // Armhole is deepest on a sleeveless vest, shallower where a sleeve joins.
  let armhole_depth = match g {
    Vest => chest_width * 0.42
    Hoodie => chest_width * 0.38
    Raincoat => chest_width * 0.40
  }
  // Raincoat belly strap is cut along the grain, length ~40% of chest.
  let strap_length = match g {
    Vest => 0.0
    Hoodie => 0.0
    Raincoat => m.chest * 0.4
  }
  let pieces = piece_count_of(g)
  // Fabric estimate stacks the actual panels of this style along the grain:
  // back panel + belly panel + one sleeve length (pair side by side) +
  // hood depth + 1cm seam allowance per cut piece. Rounded up to 5cm.
  let raw_fabric = back_length +
    belly_length +
    sleeve_length +
    hood_depth +
    strap_length +
    pieces.to_double()
  let fabric_length = (raw_fabric / 5.0).ceil() * 5.0
  Some({
    size_label: size_label(m.chest),
    chest_width: round1(chest_width),
    neck_opening: round1(neck_opening),
    back_length: round1(back_length),
    belly_length: round1(belly_length),
    fabric_length,
    ease,
    piece_count: pieces,
    sleeve_length: round1(sleeve_length),
    hood_depth: round1(hood_depth),
    armhole_depth: round1(armhole_depth),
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
      match validation_error(m) {
        Some(reason) => "测量数据不合理：" + reason
        None =>
          "测量数据不合理：请检查颈围/胸围/背长（cm）。"
      }
    Some(d) =>
      "推荐尺码: \{d.size_label}\n" +
      "放量: \{d.ease} cm\n" +
      "裁片数: \{d.piece_count} 片\n" +
      "纸样胸宽(半围): \{d.chest_width} cm\n" +
      "领口围: \{d.neck_opening} cm\n" +
      "背片长: \{d.back_length} cm\n" +
      "腹长: \{d.belly_length} cm\n" +
      "袖窿深: \{d.armhole_depth} cm\n" +
      "袖长: \{d.sleeve_length} cm\n" +
      "帽深: \{d.hood_depth} cm\n" +
      "建议备布长度: \{d.fabric_length} cm"
  }
}

///|
/// Same dog, all three styles side by side: shows how one set of
/// measurements yields different pattern pieces and fabric per style.
pub fn compare_report(m : Measurements) -> String {
  "同一量体（颈围 \{m.neck} / 胸围 \{m.chest} / 背长 \{m.back} cm）三款式对比:\n" +
  "\n[背心]\n" +
  report(m, Vest) +
  "\n\n[连帽卫衣]\n" +
  report(m, Hoodie) +
  "\n\n[雨衣]\n" +
  report(m, Raincoat)
}
