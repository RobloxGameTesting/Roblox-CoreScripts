local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local FFlagAXPlusSubscribeBannerRestyle = require(script.Parent.FFlagAXPlusSubscribeBannerRestyle)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function PlusSubscribeBanner(props)
	local tokens = useTokens()
	local showPlusIcon = props.showPlusIcon
	local testId = props.testId or "PlusSubscribeBanner"

	return React.createElement(View, {
		tag = {
			["size-full-0 auto-y padding-medium radius-medium bg-action-standard"] = FFlagAXPlusSubscribeBannerRestyle,
			["size-full-0 auto-y padding-medium stroke-standard stroke-position-inner stroke-default radius-medium"] = not FFlagAXPlusSubscribeBannerRestyle,
		},
		LayoutOrder = props.LayoutOrder,
		testId = testId,
	}, {
		Content = React.createElement(
			View,
			{ tag = "row flex-between align-y-center gap-small size-full-0 auto-y" },
			{
				Leading = React.createElement(
					View,
					{ tag = "row align-y-center fill gap-small auto-xy", LayoutOrder = 1 },
					{
						PlusIcon = if showPlusIcon
							then React.createElement(Icon, {
								name = IconName.RobloxPlus,
								size = IconSize.Medium,
								style = tokens.Color.Content.Emphasis,
								LayoutOrder = 1,
								testId = `{testId}PlusIcon`,
							})
							else nil,

						Message = React.createElement(Text, {
							tag = "fill text-body-small text-align-x-left content-emphasis",
							Text = props.message,
							LayoutOrder = 2,
						}),
					}
				),
				Subscribe = React.createElement(View, {
					tag = "auto-xy",
					LayoutOrder = 2,
					onActivated = props.onActivated,
					testId = `{testId}Action`,
				}, {
					Label = React.createElement(Text, {
						tag = "auto-xy text-body-small content-default",
						Text = `<u>{props.actionText}</u>`,
						RichText = true,
					}),
				}),
			}
		),
	})
end

return React.memo(PlusSubscribeBanner)