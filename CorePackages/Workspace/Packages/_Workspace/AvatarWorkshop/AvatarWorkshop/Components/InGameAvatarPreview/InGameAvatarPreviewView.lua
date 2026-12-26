local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Loading = Foundation.Loading
local View = Foundation.View

local CompatibilityHelperTextContainer = require(AvatarWorkshop.Components.AvatarCompatibility.CompatibilityHelperText.CompatibilityHelperTextContainer)
local AvatarPreviewContainer = require(AvatarWorkshop.Components.AvatarPreview.AvatarPreviewContainer)
local useInGameAvatarPreviewViewModel = require(script.Parent.useInGameAvatarPreviewViewModel)

local function InGameAvatarPreviewView(props)
	if props.previewProps then
		return React.createElement(View, {
			tag = "col size-full",
			LayoutOrder = props.LayoutOrder,
		}, {
			Preview = React.createElement(
				View,
				{ tag = "fill size-full-0", LayoutOrder = 1 },
				{
					AvatarPreview = React.createElement(AvatarPreviewContainer, props.previewProps),
				}
			),
			CompatibilityHelperText = React.createElement(CompatibilityHelperTextContainer, {
				currentRigType = props.currentRigType,
				LayoutOrder = 2,
			}),
		})
	end

	return React.createElement(View, {
		tag = "row align-x-center align-y-center size-full",
		LayoutOrder = props.LayoutOrder,
	}, { Loading = React.createElement(Loading) })
end

return InGameAvatarPreviewView