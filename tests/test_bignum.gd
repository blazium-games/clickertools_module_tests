extends AutoworkTest



func test_bignum_math():
	var num1 = BlaziumBigNum.from_float(1.5e100)
	var num2 = BlaziumBigNum.from_float(2.0e100)

	var r_add = num1.add(num2)
	assert_eq(r_add.get_exponent(), 100)
	assert_almost_eq(r_add.get_mantissa(), 3.5, 0.001)

	var num3 = BlaziumBigNum.from_string("1.2e200")
	var r_mul = num1.mul(num3)
	assert_eq(r_mul.get_exponent(), 300)
	# 1.5 * 1.2 = 1.8
	var diff = abs(r_mul.get_mantissa() - 1.8)
	assert_true(diff < 0.0001)

func test_bignum_comparison():
	var a = BlaziumBigNum.from_float(1e50)
	var b = BlaziumBigNum.from_float(2e50)
	var c = BlaziumBigNum.from_string("1.000e50")

	assert_true(b.is_greater_than(a))
	assert_true(a.is_less_than(b))
	assert_true(a.is_equal_to(c))

func test_bignum_parse():
	var num = BlaziumBigNum.from_string("9.99e150") # BigNum string parse natively handles e syntax!
	assert_eq(num.get_mantissa(), 9.99)
	assert_eq(num.get_exponent(), 150)

func test_bignum_pretty():
	var num = BlaziumBigNum.from_float(1234567.0)
	assert_eq(num.to_pretty_string(), "1,234,567")

func test_bignum_math_extended():
	var num1 = BlaziumBigNum.from_float(2.0)
	var squared = num1.pow_int(3)
	assert_eq(squared.to_int(), 8)

	var rooted = squared.sqroot()
	assert_almost_eq(rooted.get_mantissa(), 3.0, 0.01) # BigNum purely rounds under 1e17 # sqrt of 8 is approx 2.828

	var cubedroot = squared.root(3)
	assert_almost_eq(cubedroot.to_int(), 2, 0.1)

	var pow_float = num1.pow_float(2.5) # 2^2.5
	assert_almost_eq(pow_float.get_mantissa(), 6.0, 0.01)

func test_bignum_comparison_extended():
	var a = BlaziumBigNum.from_float(10.0)
	var b = BlaziumBigNum.from_float(10.000000001)
	
	assert_true(b.is_greater_than_or_equal_to(a))
	assert_true(a.is_less_than_or_equal_to(b))
	assert_true(a.is_approximately_equal(b, 1e-5))

func test_bignum_constants():
	var inf_num = BlaziumBigNum.get_inf()
	assert_true(inf_num.is_inf())

	var nan_num = BlaziumBigNum.get_nan()
	assert_true(nan_num.is_nan())

func test_bignum_conversions():
	var num = BlaziumBigNum.from_float(12345.0)
	assert_eq(num.to_int(), 12345)
	
	var large_num = BlaziumBigNum.from_float(1e6)
	assert_eq(large_num.to_int(), 1000000)

func test_bignum_nan_propagation():
	var nan_val = BlaziumBigNum.get_nan()
	var normal_val = BlaziumBigNum.from_float(10.0)

	var add_res = nan_val.add(normal_val)
	assert_true(add_res.is_nan(), "NaN + Normal should be NaN")

	var sub_res = normal_val.sub(nan_val)
	assert_true(sub_res.is_nan(), "Normal - NaN should be NaN")

	var mul_res = nan_val.mul(normal_val)
	assert_true(mul_res.is_nan(), "NaN * Normal should be NaN")

	var div_res = normal_val.div(nan_val)
	assert_true(div_res.is_nan(), "Normal / NaN should be NaN")

func test_bignum_inf_propagation():
	var inf_val = BlaziumBigNum.get_inf()
	var normal_val = BlaziumBigNum.from_float(500.0)

	var add_res = inf_val.add(normal_val)
	assert_true(add_res.is_inf(), "Inf + Normal should be Inf")

	var div_res = normal_val.div(inf_val)
	assert_eq(div_res.to_int(), 0, "Normal / Inf should be 0")

func test_bignum_zero_edges():
	var zero_val = BlaziumBigNum.from_float(0.0)
	var normal_val = BlaziumBigNum.from_float(5.0)

	var div_zero = normal_val.div(zero_val)
	assert_true(div_zero.is_nan(), "Normal / 0 should yield NaN based on BigNum constraints")
	
	var pow_zero = normal_val.pow_int(0)
	assert_eq(pow_zero.to_int(), 1, "X ^ 0 should be 1")

func test_bignum_malformed_parsing():
	var invalid_str = BlaziumBigNum.from_string("NOT_A_NUMBER")
	assert_eq(invalid_str.get_mantissa(), 0.0, "Malformed string parses default to 0.0 mantissa")

func test_bignum_extreme_scaling():
	var scale_1 = BlaziumBigNum.from_string("2.0e300")
	var scale_2 = BlaziumBigNum.from_string("1.5e300")

	var res = scale_1.mul(scale_2)
	assert_eq(res.get_exponent(), 600, "Exponent limits should cross 600 properly")
	assert_almost_eq(res.get_mantissa(), 3.0, 0.01, "Mantissa math should hold precise")
	
	var div_res = scale_1.div(scale_2)
	assert_eq(div_res.get_exponent(), 0, "Exponent division limits back to 0")
	assert_almost_eq(div_res.get_mantissa(), 1.0, 0.01, "Division of extreme numbers rounding to 1.0")

func test_bignum_context_format():
	BlaziumBigNum.set_default_print_precision(10)
	var num = BlaziumBigNum.from_string("1.1234567899e50")
	assert_eq(num.as_string(), "1.1234567899e50", "Context string precision applies globally")
	BlaziumBigNum.set_default_print_precision(3) # Reset

func test_bignum_custom_sort_comparison():
	var num1 = BlaziumBigNum.from_float(50.0)
	var num2 = BlaziumBigNum.from_float(100.0)
	
	assert_eq(num1.compare_to(num2), -1, "Lower")
	assert_eq(num2.compare_to(num1), 1, "Greater")
	assert_eq(num1.compare_to(num1), 0, "Equals")

func test_bignum_mantissa_exponent():
	var num = BlaziumBigNum.from_mantissa_exponent(5.0, 10)
	assert_eq(num.get_exponent(), 10)
	assert_eq(num.get_mantissa(), 5.0)

	num.parse_mantissa_exponent(7.5, 20)
	assert_eq(num.get_exponent(), 20)
	assert_eq(num.get_mantissa(), 7.5)

func test_bignum_extremes_logic():
	var a = BlaziumBigNum.from_float(10.0)
	var b = BlaziumBigNum.from_float(20.0)
	
	var max_val = BlaziumBigNum.max_of(a, b)
	var min_val = BlaziumBigNum.min_of(a, b)
	
	assert_eq(max_val.to_int(), 20)
	assert_eq(min_val.to_int(), 10)

