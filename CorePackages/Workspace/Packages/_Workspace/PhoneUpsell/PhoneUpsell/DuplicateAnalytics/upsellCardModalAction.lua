return function(object, value, field, aType, origin, section, errorCode)
	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(aType) == "string", "Expected actionType to be a string")

	local v = {
		aType = aType,
		origin = origin,
		section = section,
		errorCode = errorCode,
		field = field,
	}

	object:setRBXEventStream(value, "modalAction", v)
end