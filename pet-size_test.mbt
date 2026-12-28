///|
test "size label boundaries" {
  assert_eq(@pet-size.size_label(25.0), "XS")
  assert_eq(@pet-size.size_label(35.0), "S")
  assert_eq(@pet-size.size_label(45.0), "M")
  assert_eq(@pet-size.size_label(60.0), "L")
  assert_eq(@pet-size.size_label(75.0), "XL")
  assert_eq(@pet-size.size_label(90.0), "XXL")
}

///|
test "hoodie pattern dims for a corgi-like dog" {
  let m : @pet-size.Measurements = { neck: 34.0, chest: 52.0, back: 38.0, }
  match @pet-size.pattern_dims(m, Hoodie) {
    Some(d) => {
      assert_eq(d.size_label, "L")
      assert_eq(d.chest_width, 29.0)
      assert_eq(d.neck_opening, 37.0)
      assert_eq(d.back_length, 38.0)
      assert_eq(d.belly_length, 27.4)
      assert_eq(d.fabric_length, 90.0)
      assert_eq(d.ease, 6.0)
    }
    None => fail("expected Some")
  }
}

///|
test "raincoat has more ease than vest" {
  let m : @pet-size.Measurements = { neck: 24.0, chest: 36.0, back: 28.0, }
  let vest = @pet-size.pattern_dims(m, Vest).unwrap()
  let rain = @pet-size.pattern_dims(m, Raincoat).unwrap()
  assert_true(rain.chest_width > vest.chest_width)
  assert_eq(vest.size_label, "S")
}

///|
test "invalid measurements rejected" {
  let bad : @pet-size.Measurements = { neck: 50.0, chest: 30.0, back: 28.0, }
  assert_true(@pet-size.pattern_dims(bad, Vest) is None)
  let tiny : @pet-size.Measurements = { neck: 5.0, chest: 10.0, back: 8.0, }
  assert_true(@pet-size.pattern_dims(tiny, Vest) is None)
}

///|
test "size chart has 6 rows and markdown header" {
  assert_eq(@pet-size.size_chart().length(), 6)
  let md = @pet-size.size_chart_markdown()
  assert_true(md.contains("XS"))
  assert_true(md.contains("XXL"))
}

///|
test "report mentions size" {
  let m : @pet-size.Measurements = { neck: 34.0, chest: 52.0, back: 38.0, }
  assert_true(@pet-size.report(m, Hoodie).contains("L"))
}
