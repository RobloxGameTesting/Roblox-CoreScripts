local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagAvatarWorkshopPreviewCategoryFocus = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopPreviewCategoryFocus)
local InGameAvatarPreviewContainer = require(AvatarWorkshop.Components.InGameAvatarPreview.InGameAvatarPreviewContainer)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)

local function CurrentAvatarPreviewView(props)
	return React.createElement(
		Foundation.View,
		{ tag = "size-full-full", testId = "avatar-workshop-avatar-preview" },
		{
			Preview = if props.avatarState
				then React.createElement(InGameAvatarPreviewContainer, {
					avatarState = props.avatarState,
					pageData = if FFlagAvatarWorkshopPreviewCategoryFocus then props.pageData else nil,
				})
				elseif props.loadFailed then React.createElement(
					Foundation.View,
					{ tag = "size-full padding-large", testId = "avatar-workshop-avatar-preview-error" },
					{
						ErrorState = React.createElement(Foundation.Empty, {
							text = props.loadErrorText,
							button = {
								text = props.tryAgainText,
								onActivated = props.onTryAgain,
							},
						}),
					}
				)
				else React.createElement(
					Foundation.View,
					{
						tag = "row align-x-center align-y-center size-full",
						testId = "avatar-workshop-avatar-preview-loading",
					},
					{
						Loading = React.createElement(Foundation.Loading),
					}
				),
		}
	)
end

return CurrentAvatarPreviewView