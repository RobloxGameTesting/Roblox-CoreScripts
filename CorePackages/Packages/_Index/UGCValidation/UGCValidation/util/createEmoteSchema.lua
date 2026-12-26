local names = {
	"ThumbnailCharacterRotation",
	"ThumbnailHorizontalOffset",
	"ThumbnailKeyframe",
	"ThumbnailVerticalOffset",
	"ThumbnailZoom",
	"ThumbnailTime",
	"ThumbnailFieldOfView",
}

local function createEmoteSchema()
	local animation = {
		ClassName = "Animation",
		_children = {},
	}

	for _, name in names do
		table.insert(animation._children, {
			Name = name,
			ClassName = "NumberValue",
			_optional = true,
		})
	end
	return animation
end

return createEmoteSchema