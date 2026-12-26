local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useAboutSectionHeight = require(ProfilePlatform.Hooks.useAboutSectionHeight)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local Enums = require(ProfilePlatform.Common.Enums)

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Localization = require(parent.Localization)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Responsive = require(parent.Responsive)

local useScreenSize = RobloxAppHooks.useScreenSize
local useIsSpatial = Responsive.useIsSpatial
local usePreferredInput = Responsive.usePreferredInput
local useLocalization = Localization.Hooks.useLocalization
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local ExpandableTextArea = UIBlox.App.Text.ExpandableTextArea
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local View = Foundation.View

local function Description(props)
	local tokens = useTokens()
	local screenSize = useScreenSize()
	local dynamicSizeMargin, fn = useDynamicSizeMargin()
	local profileWrapperContext = useProfileWrapperContext()
	local bodyMedium = tokens.Typography.BodyMedium
	local state, setState = React.useState(screenSize.X)
	local profileType = profileWrapperContext.profileType

	local localization = useLocalization({ moreText = TextKeys.More, noBioYet = TextKeys.NoBioYet })
	local text = props.description

	local isSpatial = useIsSpatial()
	local isDirectional = usePreferredInput() == Responsive.Input.Directional
	local v = isSpatial or isDirectional

	local aboutSectionHeight, v2 = useAboutSectionHeight(text, state, dynamicSizeMargin)

	local y = if FFlagProfilePlatformNewProfileHeader
		then v2
		else React.useMemo(function()
			local text2 = string.gsub(text or "", "[\r\n]+", " ")
			local y = GetTextSize(
				text2,
				bodyMedium.FontSize,
				bodyMedium.Font,
				Vector2.new(math.huge, math.huge),
				{ addTemporaryPadding = false }
			).Y
			local v3 = if v then 2.6 else 2
			return y * v3
		end, { text, bodyMedium.FontSize, bodyMedium.Font, v })

	local v3 = if FFlagProfilePlatformNewProfileHeader then aboutSectionHeight > v2 else nil

	local uiSizeConstraint = React.useMemo(function()
		local x = state - dynamicSizeMargin * 2
		return (React.createElement("UISizeConstraint", { MaxSize = Vector2.new(x, y) }))
	end, { y, state, dynamicSizeMargin })

	if text == nil or text == "" then
		if FFlagProfilePlatformNewProfileHeader then
			return nil
		end
		text = localization.noBioYet
	end

	if profileType == Enums.ProfileTypes.User or profileType == Enums.ProfileTypes.Contact then
		return React.createElement("Frame", {
			LayoutOrder = props.layoutOrder,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			[React.Change.AbsoluteSize] = function(guiObject)
				fn(guiObject)
				setState(guiObject.AbsoluteSize.X)
			end,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, dynamicSizeMargin),
				PaddingRight = UDim.new(0, dynamicSizeMargin),
			}),
			DescriptionContainer = React.createElement(
				View,
				{ tag = "size-full col gap-xsmall" },
				{
					Description = React.createElement(Text, {
						Text = text,
						LayoutOrder = 1,
						fontStyle = bodyMedium,
						tag = "auto-xy text-wrap text-align-x-left text-align-y-top text-truncate-split",
					}, { UISizeConstraint = uiSizeConstraint }),
					MoreButton = if FFlagProfilePlatformNewProfileHeader
						then (if v3 then React.createElement(Text, {
							Text = `<u>{localization.moreText}</u>`,
							LayoutOrder = 2,
							fontStyle = tokens.Typography.TitleMedium,
							RichText = true,
							tag = "auto-xy text-wrap text-align-x-left text-align-y-top text-truncate-split",
							onActivated = props.onActivateMoreButton,
						}) else nil)
						else React.createElement(Text, {
							Text = `<u>{localization.moreText}</u>`,
							LayoutOrder = 2,
							fontStyle = tokens.Typography.TitleMedium,
							RichText = true,
							tag = "auto-xy text-wrap text-align-x-left text-align-y-top text-truncate-split",
							onActivated = props.onActivateMoreButton,
						}),
				}
			),
		})
	end
	return React.createElement(HorizontalPageMargin, {
		layoutOrder = props.layoutOrder,
		backgroundTransparency = 1,
		size = UDim2.new(1, 0, 0, 0),
		useAutomaticSizing = true,
	}, {
		Description = React.createElement(ExpandableTextArea, {
			Text = props.description,
			compactNumberOfLines = 3,
			padding = Vector2.new(0, 0),
		}),
	})
end

return Description