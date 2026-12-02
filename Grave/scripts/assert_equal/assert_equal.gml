///@function assert_equal(_actual, _expected, _label)
///@description Throws a formatted mismatch error when actual != expected.
function assert_equal(_actual, _expected, _label){
	if (_actual != _expected) {
        throw _label + " mismatch (expected: " + string(_expected) + ", actual: " + string(_actual) + ")";
    }
}