extends Node


func append_uinque(arr: Array, value) -> bool:
	if arr.has(value):
		return false
	
	arr.append(value)
	return true
