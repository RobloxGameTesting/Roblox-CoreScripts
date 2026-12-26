local MusicPicker = script:FindFirstAncestor("MusicPicker")
local parent = MusicPicker.Parent

local React = require(parent.React)

local MusicPickerTypes = require(MusicPicker.Types.MusicPickerTypes)

local v = {
	previewingId = nil,
	togglePreview = function() end,
	savedIds = {},
	toggleSaved = function() end,
}

local context = React.createContext(v)

return context