local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Image = Foundation.Image

local useCallback = React.useCallback

local function StickerPickerItem(props)
	local stickerURI = props.stickerURI
	local onStickerSelected = props.onStickerSelected

	local callback = useCallback(function()
		if onStickerSelected then
			onStickerSelected(stickerURI)
		end
	end, { onStickerSelected, stickerURI })

	return React.createElement(Image, {
		LayoutOrder = props.layoutOrder,
		onActivated = if onStickerSelected then callback else nil,
		Image = stickerURI,
		ScaleType = Enum.ScaleType.Fit,
		BackgroundTransparency = 1,
		tag = "size-1000-1000 radius-medium",
	})
end

return StickerPickerItem