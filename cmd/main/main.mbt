///|
/// Demo entry: three example dogs, three garment types, plus size chart.
/// Run with `moon run cmd/main` from the project root.
fn main {
  let corgi : @lib.Measurements = { neck: 34.0, chest: 52.0, back: 38.0, }
  println(@lib.compare_report(corgi))
  println("\n== 柯基 / 连帽卫衣 ==")
  println(@lib.report(corgi, Hoodie))
  let poodle : @lib.Measurements = { neck: 24.0, chest: 36.0, back: 28.0, }
  println("\n== 泰迪 / 背心 ==")
  println(@lib.report(poodle, Vest))
  let frenchie : @lib.Measurements = { neck: 38.0, chest: 56.0, back: 34.0, }
  println("\n== 法斗 / 雨衣 ==")
  println(@lib.report(frenchie, Raincoat))
  println("\n== 标准尺码表 ==")
  println(@lib.size_chart_markdown())
}
