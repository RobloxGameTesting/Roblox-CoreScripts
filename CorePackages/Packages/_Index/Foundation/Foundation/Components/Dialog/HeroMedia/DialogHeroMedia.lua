local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local DialogSize = require(Foundation.Enums.DialogSize)

local useDialog = require(script.Parent.Parent.useDialog)
local withDefaults = require(Foundation.Utility.withDefaults)
local useDialogVariants = require(script.Parent.Parent.useDialogVariants).useDialogVariants

local v = { height = UDim.new(1, 0) }

local function DialogHeroMedia(p)
	local result = withDefaults(p, v)
	local dialog = useDialog()
	local dialogVariants = useDialogVariants()

	React.useEffect(function()
		dialog.setHasHeroMedia(true)

		return function()
			dialog.setHasHeroMedia(false)
		end
	end, {})

	local offsetX = dialogVariants.heroMedia.offsetX

	return React.createElement(View, {
		tag = dialogVariants.heroMediaWrapper.tag,
		LayoutOrder = Constants.MIN_LAYOUT_ORDER,
		testId = `{dialog.testId}--hero-media`,
	}, {
		Image = React.createElement(Image, {
			Image = result.media,
			imageStyle = result.mediaStyle,
			backgroundStyle = result.backgroundStyle,
			tag = dialogVariants.heroMedia.tag,
			aspectRatio = result.aspectRatio,
			ScaleType = result.scaleType,
			testId = `{dialog.testId}--hero-media-image`,
			Position = UDim2.fromOffset(-offsetX, 0),
			Size = UDim2.new(1, offsetX * 2, result.height.Scale, result.height.Offset),
		}),
	})
end

return DialogHeroMedia