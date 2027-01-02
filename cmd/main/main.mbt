///|
/// Command-line entry.
///
/// - `moon run cmd/main` runs the built-in demo (three example dogs
///   plus the standard size chart).
/// - `moon run cmd/main -- <neck> <chest> <back>` prints the
///   three-style comparison for one dog (measurements in cm).
/// - Adding a garment name (`vest` / `hoodie` / `raincoat`) as a
///   fourth argument prints only that style's report.
/// - `--help` / `-h` prints usage. Bad arguments print usage plus the
///   specific error and exit nonzero instead of crashing.

///|
fn usage() -> String {
  "用法:\n" +
  "  moon run cmd/main                              运行内置演示（三例 + 尺码表）\n" +
  "  moon run cmd/main -- <颈围> <胸围> <背长>       输出该量体的三款式对比\n" +
  "  moon run cmd/main -- <颈围> <胸围> <背长> <款式> 输出单款报告\n" +
  "  moon run cmd/main -- --help                    显示本用法\n" +
  "\n" +
  "量体单位为 cm，例如: moon run cmd/main -- 34 52 38\n" +
  "款式可选: vest（背心）/ hoodie（连帽卫衣）/ raincoat（雨衣），" +
  "例如: moon run cmd/main -- 34 52 38 hoodie"
}

///|
/// Parse a measurement argument; None when it is not a number.
fn parse_measurement(s : String) -> Double? {
  Some(@string.parse_double(s)) catch {
    _ => None
  }
}

///|
/// Print an argument error plus usage, then exit nonzero.
fn fail(message : String) -> Unit {
  println("错误: \{message}")
  println("")
  println(usage())
  @env.exit(1)
}

///|
/// The original built-in demo, unchanged: three example dogs, three
/// garment types, plus the standard size chart.
fn demo() -> Unit {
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

///|
fn main {
  // args()[0] is the executable (wasm) path; the rest are user arguments.
  let argv = @env.args()
  let args : Array[String] = []
  for i = 1; i < argv.length(); i = i + 1 {
    args.push(argv[i])
  }
  if args.length() == 0 {
    demo()
    return
  }
  if args.length() == 1 && (args[0] == "--help" || args[0] == "-h") {
    println(usage())
    return
  }
  if args.length() != 3 && args.length() != 4 {
    fail(
      "参数个数不对: 需要 3 个量体参数（颈围 胸围 背长，可选第 4 个款式），" +
      "实际收到 \{args.length()} 个。",
    )
    return
  }
  let names = ["颈围", "胸围", "背长"]
  let values : Array[Double] = []
  for i = 0; i < 3; i = i + 1 {
    match parse_measurement(args[i]) {
      Some(v) => values.push(v)
      None =>
        fail(
          "\{names[i]}参数 \"\{args[i]}\" 不是数字（单位 cm，例如 34 或 34.5）。",
        )
    }
  }
  let m : @lib.Measurements = {
    neck: values[0],
    chest: values[1],
    back: values[2],
  }
  if args.length() == 3 {
    // Implausible measurements surface through validation_error inside
    // the report instead of a crash.
    println(@lib.compare_report(m))
    return
  }
  let garment : @lib.Garment? = match args[3] {
    "vest" => Some(Vest)
    "hoodie" => Some(Hoodie)
    "raincoat" => Some(Raincoat)
    _ => None
  }
  match garment {
    Some(g) => println(@lib.report(m, g))
    None =>
      fail(
        "款式参数 \"\{args[3]}\" 不认识: 只能是 vest（背心）/ " +
        "hoodie（连帽卫衣）/ raincoat（雨衣）。",
      )
  }
}
