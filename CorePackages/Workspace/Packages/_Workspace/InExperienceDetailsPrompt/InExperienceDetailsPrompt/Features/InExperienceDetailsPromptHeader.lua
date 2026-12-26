local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local DataHydration = require(parent.DataHydration)

local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local Radius = Foundation.Enums.Radius
local Sheet = Foundation.Sheet
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue

local InExperienceDetailsPromptSubtitle = require(InExperienceDetailsPrompt.Features.InExperienceDetailsPromptSubtitle)
local useImageLoadingState = require(InExperienceDetailsPrompt.Hooks.useImageLoadingState)

local function InExperienceDetailsPromptHeader(props)
	local tokens = useTokens()
	local scaledValue = useScaledValue(200)
	local scaledValue2 = useScaledValue(150)
	local imageLoadingState = useImageLoadingState(props.imageUri)

	return React.createElement(Sheet.Header, nil, {
		Content = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row gap-small size-full-0 auto-y items-center padding-top-medium" },
			{
				GameIcon = if imageLoadingState
					then React.createElement(Image, {
						LayoutOrder = 1,
						Image = props.imageUri,
						Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1200),
						cornerRadius = UDim.new(0, tokens.Radius.Medium),
					})
					else React.createElement(Skeleton, {
						LayoutOrder = 1,
						Size = UDim2.fromOffset(tokens.Size.Size_1200, tokens.Size.Size_1200),
						radius = Radius.Medium,
					}),
				TextContainer = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col gap-xxsmall fill auto-xy" },
					{
						Title = if props.name
							then React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.name,
								tag = "text-heading-small content-emphasis auto-xy text-truncate-end",
							})
							else React.createElement(Skeleton, {
								LayoutOrder = 1,
								Size = UDim2.fromOffset(scaledValue, tokens.Size.Size_600),
							}),
						Subtitle = if props.creator
							then React.createElement(InExperienceDetailsPromptSubtitle, {
								creator = props.creator,
								layoutOrder = 2,
							})
							else React.createElement(Skeleton, {
								LayoutOrder = 2,
								Size = UDim2.fromOffset(scaledValue2, tokens.Size.Size_500),
							}),
					}
				),
			}
		),
	})
end

return InExperienceDetailsPromptHeader