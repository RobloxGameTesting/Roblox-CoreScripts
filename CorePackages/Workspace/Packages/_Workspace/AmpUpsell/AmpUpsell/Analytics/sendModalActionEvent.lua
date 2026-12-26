return function(p, p2: string, origin: string, aType: string)
	local v = {
		aType = aType,
		origin = origin,
	}
	p.sendEventDeferred(p2, "modalAction", v)
end