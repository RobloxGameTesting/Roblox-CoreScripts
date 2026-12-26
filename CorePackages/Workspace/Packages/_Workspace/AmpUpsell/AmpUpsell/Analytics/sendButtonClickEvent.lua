return function(p, p2: string, origin: string, btn: string)
	local v = {
		origin = origin,
		btn = btn,
	}
	p.sendEventDeferred(p2, "buttonClick", v)
end