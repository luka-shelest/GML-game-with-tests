///@function assert_true(_condition, _message)
///@description Throws an exception if the boolean condition evaluates to false.
function assert_true(_condition, _message){
	if (!_condition) {
       throw _message;
    }
}