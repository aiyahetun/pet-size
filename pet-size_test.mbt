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
      assert_eq(d.fabric_length, 110.0)
      assert_eq(d.piece_count, 9)
      assert_eq(d.sleeve_length, 12.9)
      assert_eq(d.hood_depth, 18.7)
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

///|
test "same dog, three styles differ in pieces and fabric" {
  let m : @pet-size.Measurements = { neck: 34.0, chest: 52.0, back: 38.0, }
  let vest = @pet-size.pattern_dims(m, Vest).unwrap()
  let hoodie = @pet-size.pattern_dims(m, Hoodie).unwrap()
  let rain = @pet-size.pattern_dims(m, Raincoat).unwrap()
  // Same size label, but pattern pieces and fabric diverge by style.
  assert_eq(vest.size_label, hoodie.size_label)
  assert_eq(vest.piece_count, 5)
  assert_eq(hoodie.piece_count, 9)
  assert_eq(rain.piece_count, 7)
  assert_eq(vest.sleeve_length, 0.0)
  assert_eq(vest.hood_depth, 0.0)
  assert_true(hoodie.sleeve_length > rain.sleeve_length)
  assert_true(rain.back_length > hoodie.back_length)
  assert_true(hoodie.back_length > vest.back_length)
  assert_eq(vest.fabric_length, 65.0)
  assert_eq(hoodie.fabric_length, 110.0)
  assert_eq(rain.fabric_length, 130.0)
  assert_true(@pet-size.compare_report(m).contains("三款式对比"))
}

///|
test "validation_error names zero and negative fields" {
  let zero : @pet-size.Measurements = { neck: 0.0, chest: 52.0, back: 38.0, }
  assert_true(
    @pet-size.validation_error(zero).unwrap().contains("颈围必须大于 0"),
  )
  let neg : @pet-size.Measurements = { neck: 34.0, chest: -52.0, back: 38.0, }
  assert_true(
    @pet-size.validation_error(neg).unwrap().contains("胸围必须大于 0"),
  )
  let neg_back : @pet-size.Measurements = {
    neck: 34.0,
    chest: 52.0,
    back: -1.0,
  }
  assert_true(
    @pet-size.validation_error(neg_back)
    .unwrap()
    .contains("背长必须大于 0"),
  )
  assert_true(@pet-size.pattern_dims(zero, Vest) is None)
}

///|
test "validation_error catches chest smaller than neck" {
  let swapped : @pet-size.Measurements = {
    neck: 52.0,
    chest: 34.0,
    back: 38.0,
  }
  let reason = @pet-size.validation_error(swapped).unwrap()
  assert_true(reason.contains("小于颈围"))
  assert_true(@pet-size.report(swapped, Hoodie).contains("小于颈围"))
}

///|
test "validation_error catches extreme back-to-chest ratio and out of range" {
  // Back far too short for the chest: likely a unit mix-up.
  let stubby : @pet-size.Measurements = {
    neck: 34.0,
    chest: 100.0,
    back: 20.0,
  }
  assert_true(
    @pet-size.validation_error(stubby).unwrap().contains("比例异常"),
  )
  // Back far too long for the chest.
  let stretched : @pet-size.Measurements = {
    neck: 20.0,
    chest: 30.0,
    back: 60.0,
  }
  assert_true(
    @pet-size.validation_error(stretched).unwrap().contains("比例异常"),
  )
  let huge : @pet-size.Measurements = { neck: 34.0, chest: 200.0, back: 38.0, }
  assert_true(
    @pet-size.validation_error(huge).unwrap().contains("超出合理范围"),
  )
  // A bulldog-like short back (ratio ~0.54) must still pass.
  let bulldog : @pet-size.Measurements = {
    neck: 38.0,
    chest: 56.0,
    back: 30.0,
  }
  assert_true(@pet-size.validation_error(bulldog) is None)
  assert_true(@pet-size.validate(bulldog))
}
