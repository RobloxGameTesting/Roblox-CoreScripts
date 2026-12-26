local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize

local function makeBackButton(onActivated)
	return function()
		return React.createElement(IconButton, {
			size = UDim2.fromOffset(0, 0),
			iconSize = IconSize.Medium,
			icon = Images["icons/navigation/pushBack"],
			onActivated = onActivated,
		})
	end
end

return makeBackButton