return function(object, value, field, aType, origin, btn, section)
	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(field) == "string", "Expected field to be a string")
	assert(type(aType) == "string", "Expected actionType to be a string")

	if origin ~= nil then
		assert(type(origin) == "string", "Expected origin to be a string")
	end

	if btn ~= nil then
		assert(type(btn) == "string", "Expected btn to be a string")
	end

	local v = {
		field = field,
		aType = aType,
		origin = origin,
		btn = btn,
		section = section,
	}

	object:setRBXEventStream(value, "formInteraction", v)
end