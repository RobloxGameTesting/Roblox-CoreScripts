local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local Types = require(ProfilePlatform.Components.CTARow.Types)
local Enums = require(ProfilePlatform.Common.Enums)

local React = require(parent.React)
local CTAButton = require(ProfilePlatform.Components.CTARow.CTAButton)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local PopoverAlign = Foundation.Enums.PopoverAlign
local useTokens = Foundation.Hooks.useTokens

local useDisabledReasonText = require(ProfilePlatform.Components.ProfileActionBar.useDisabledReasonText)

local FFlagEnableProfilePlatformDisabledReasonText = require(ProfilePlatform.Flags.FFlagEnableProfilePlatformDisabledReasonText)

local function CTAButtonsRow(props)
	local tokens = if FFlagEnableProfilePlatformDisabledReasonText then useTokens() else nil

	local v = if FFlagEnableProfilePlatformDisabledReasonText
		then React.useMemo(function()
			for _, button in props.buttonList do
				if button.disabledReason then
					return button.disabledReason
				end
			end
			return nil
		end, { props.buttonList })
		else nil

	local text = if FFlagEnableProfilePlatformDisabledReasonText then useDisabledReasonText(v) else nil

	local children = React.useMemo(function()
		local children = {}
		for layoutOrder, buttonItem in props.buttonList do
			children[`CTAButton_{layoutOrder}`] = React.createElement(CTAButton, {
				buttonItem = buttonItem,
				layoutOrder = layoutOrder,
				align = if layoutOrder <= #props.buttonList / 2 then PopoverAlign.Start else PopoverAlign.End,
			})
		end
		return children
	end, { props.buttonList })

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, {
		ButtonRow = React.createElement(
			View,
			{ tag = "row gap-small size-full-0 auto-y", LayoutOrder = 0 },
			children
		),

		DisabledReasonText = if FFlagEnableProfilePlatformDisabledReasonText and text and tokens
			then React.createElement(Text, {
				LayoutOrder = 1,
				Text = text,
				TextWrapped = true,
				fontStyle = tokens.Typography.CaptionMedium,
				colorStyle = tokens.Color.Content.Emphasis,
				tag = "size-full-0 auto-y text-align-x-left text-align-y-bottom",
			})
			else nil,
	})
end

return CTAButtonsRow