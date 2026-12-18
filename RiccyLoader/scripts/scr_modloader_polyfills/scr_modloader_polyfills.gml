_riccyloader_trace("RiccyLoader: Loading polyfills...");
var s = {"s":1}
try{
	struct_exists(s, "s");
}catch(e){
	function struct_exists(struct, name){
		return variable_struct_exists(struct, name)
	}
	
}

try{
	struct_get(s, "s");
}catch(e){
	function struct_get(struct, name){
		return variable_struct_get(struct, name)
	}
	
}

try{
	struct_set(s, "a", 1);
}catch(e){
	function struct_set(struct, name, val){
		variable_struct_set(struct, name, val);
	}
	
}

try{
	struct_get_names(s)
}catch(e){
	function struct_get_names(struct){
		return variable_struct_get_names(struct)
	}
	
}

try{
	struct_names_count(s)
}catch(e){
	function struct_names_count(struct_id){
		return variable_struct_names_count(struct_id)
	}

}

var s = []
try{
	array_foreach(s, function(a, b){})
}catch(e){
	function array_foreach(arr, func){
		for (var i = 0; i<array_length(arr); i++) {
		    func(arr[i], i)
		}
	}
}
try{
	array_all(s, function(a, b){})
}catch(e){
	function array_all(arr, func){
		for (var i = 0; i<array_length(arr); i++) {
		    if !func(arr[i], i){return false}
		}
	}
	return true;
}
try{
	array_contains(s, 1);
}catch(e){
	function array_contains(array, value, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if array[i] == value
					return true
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if array[i] == value
					return true
			}
		}
		
		return false
	}
}


try{
	array_get_index(s, 1);
}catch(e){
	function array_get_index(array, value, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if array[i] == value
					return i
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if array[i] == value
					return i
			}
		}
		
		return -1
	}
}

try{
	array_any([], function(a, b){return true});
}catch(e){
	function array_any(array, func, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if func(array[i], i)
					return true
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if func(array[i], i)
					return true
			}
		}
		
		return false
	}
}

try{
	array_contains_ext(s, [1]);
}catch(e){
	function array_contains_ext(array, values, matchall=false, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		var didfound = false;
		if length > 0{
			for (var j = 0; j < array_length(values); j++){
				t = 0
				for (var i = offset; i < array_length(array); i++){
					t++;
					if t > length
						break
					if array[i] == values[j]{
						if !matchall
							return true
						didfound = true;
						break
					}
				}
				if !didfound && matchall
					return false
				didfound = false;
			}
		} else{
			length = abs(length)
			for (var j = 0; j < array_length(values); j++){
				t = 0
				for (var i = offset; i >= 0; i--){
					t++;
					if t > length
						break
					if array[i] == values[j]{
						if !matchall
							return true
						didfound = true
						break
					}
				}
				if !didfound && matchall
					return false
				didfound = false;
			}
		}
				
		return matchall
	}
}

try{
	array_concat([], [])
}catch(e){
	function array_concat(){
		var s = []
		for (var i = 0; i < argument_count; i++){
			var arr = argument[i];
			if is_array(arr){
				for (var j = 0; j < array_length(arr); j++){
					array_push(s, arr[j])
				}
			}
		}
		return s
	}
}

var s = [1]
try{
	array_first(s)
}catch(e){
	function array_first(arr){
		if array_length(arr) == 0 return undefined
		return arr[0];
	}
}

try{
	array_last(s)
}catch(e){
	function array_last(arr){
		if array_length(arr) == 0 return undefined
		return arr[array_length(arr)-1];
	}
}

try{
	struct_remove(s, "s")
}catch(e){
	function struct_remove(struct, name){
		variable_struct_remove(struct, name)
	}
	
}

_riccyloader_trace("Loaded polyfills successfully.");
