return function(p)
	local v = {}

	v.metadata = p.fromString("accountinformation:metadata")
	v.phone = p.fromString("accountinformation:phone")

	return v
end