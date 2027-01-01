///|
/// Web demo entry points, compiled to JavaScript with
/// `moon build --target js --release`. The generated module is copied to
/// `docs/pet-size.js` and imported by `docs/index.html`, so the browser
/// demo runs the exact same MoonBit calculation code as the library and
/// the CLI demo — no formula is re-implemented in JavaScript.

///|
/// Validation reason for the demo form, or "" when measurements pass.
/// Same rules and wording as `validation_error` in the library.
#export_name("validationError")
pub fn validation_error_js(
  neck : Double,
  chest : Double,
  back : Double,
) -> String {
  match @lib.validation_error({ neck, chest, back, }) {
    Some(reason) => reason
    None => ""
  }
}

///|
/// One style's dimensions as a JSON object fragment.
fn style_json(name : String, d : @lib.PatternDims) -> String {
  "{\"name\":\"" +
  name +
  "\",\"ease\":" +
  d.ease.to_string() +
  ",\"pieceCount\":" +
  d.piece_count.to_string() +
  ",\"chestWidth\":" +
  d.chest_width.to_string() +
  ",\"neckOpening\":" +
  d.neck_opening.to_string() +
  ",\"backLength\":" +
  d.back_length.to_string() +
  ",\"bellyLength\":" +
  d.belly_length.to_string() +
  ",\"sleeveLength\":" +
  d.sleeve_length.to_string() +
  ",\"hoodDepth\":" +
  d.hood_depth.to_string() +
  ",\"armholeDepth\":" +
  d.armhole_depth.to_string() +
  ",\"fabricLength\":" +
  d.fabric_length.to_string() +
  "}"
}

///|
/// Recommended size plus vest / hoodie / raincoat dimensions as JSON.
/// Returns {"error": "..."} with the validation reason when the
/// measurements are implausible.
#export_name("compareJson")
pub fn compare_json(neck : Double, chest : Double, back : Double) -> String {
  let m : @lib.Measurements = { neck, chest, back, }
  match @lib.validation_error(m) {
    Some(reason) => "{\"error\":\"" + reason + "\"}"
    None => {
      // validation passed, so pattern_dims cannot return None here
      let vest = @lib.pattern_dims(m, Vest).unwrap()
      let hoodie = @lib.pattern_dims(m, Hoodie).unwrap()
      let raincoat = @lib.pattern_dims(m, Raincoat).unwrap()
      "{\"size\":\"" +
      vest.size_label +
      "\",\"styles\":[" +
      style_json("背心", vest) +
      "," +
      style_json("连帽卫衣", hoodie) +
      "," +
      style_json("雨衣", raincoat) +
      "]}"
    }
  }
}
