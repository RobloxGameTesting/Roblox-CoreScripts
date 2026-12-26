local ScreenItem = {}

ScreenItem.Priority = {
	Default = 1,
	Overlay = 2,
	Elevated = 3,
	Immediate = 4,
}

function ScreenItem.new(id, priority, data)
	local v = {}

	v.id = id
	v.priority = priority
	v.createdAt = tick()
	v.data = data

	return v
end

return ScreenItem