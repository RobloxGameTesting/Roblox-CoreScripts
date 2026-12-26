local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local GalleryButtonContentView = require(script.Parent.GalleryButtonContentView)
local Types = require(parent.Types)

local useGalleryButtonContentViewModel = require(script.Parent.useGalleryButtonContentViewModel)

local function GalleryButtonContent(props)
	local galleryButtonContentViewModel = useGalleryButtonContentViewModel(props.latestCapture)

	return React.createElement(GalleryButtonContentView, galleryButtonContentViewModel)
end

return React.memo(GalleryButtonContent)