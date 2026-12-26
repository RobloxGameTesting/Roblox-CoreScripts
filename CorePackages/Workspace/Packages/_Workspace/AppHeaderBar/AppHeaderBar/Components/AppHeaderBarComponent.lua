local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)
local Cryo = require(parent2.Cryo)
local Foundation = require(parent2.Foundation)
local GetTextSize = require(parent2.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = UIBlox.Core.Style.useStyle
local HeaderBar = UIBlox.App.Bar.HeaderBar
local UtilityActionIcon = UIBlox.App.Button.UtilityActionIcon

local SharedFlags = require(parent2.SharedFlags)

local FFlagLuaAppAddTestIdsForArrow = SharedFlags.FFlagLuaAppAddTestIdsForArrow
local defineFastFlag = game:DefineFastFlag("AppHeaderBarUseSizeFull", false)
local FFlagEnableClassicThemeHeaderBackground = SharedFlags.FFlagEnableClassicThemeHeaderBackground

local AppHeaderBarClassicThemeBackground =
	if FFlagEnableClassicThemeHeaderBackground then require(script.Parent.AppHeaderBarClassicThemeBackground) else nil

local useClassicThemeHeaderBackgroundConfig = if FFlagEnableClassicThemeHeaderBackground
	then require(script.Parent.Parent.Hooks.useClassicThemeHeaderBackgroundConfig)
	else nil

local Types = require(parent.Types)

local v = {
	automaticHeight = false,
	hasDivider = false,
	onMedia = false,
	isTitleCentered = false,
	enableHeaderImageBackground = if FFlagEnableClassicThemeHeaderBackground then false else nil,
	utilitiesGap = UDim.new(0, 0),
}

local function BarTitle(props)
	local style = useStyle()
	local tokens = style.Tokens

	local layoutOrder = props.layoutOrder
	local title = props.title
	local titleFont = props.titleFont or tokens.Typography.HeadingLarge
	local onMedia = props.onMedia
	local v = if onMedia then tokens.Color.Extended.White.White_100 else tokens.Color.Content.Emphasis

	local udim = React.useMemo(function(): UDim2
		local vector2 = Vector2.new(math.huge, math.huge)
		local textSize = GetTextSize(title, titleFont.FontSize, titleFont.Font, vector2, {
			addTemporaryPadding = false,
		})
		return UDim2.fromOffset(textSize.X + 2, textSize.Y + tokens.Size.Size_50 * 2)
	end, { title, titleFont.FontSize, titleFont.Font, tokens })

	return React.createElement(
		"TextLabel",
		{
			LayoutOrder = layoutOrder,
			Size = udim,
			BackgroundTransparency = 1,
			Text = title,
			FontFace = normalizeFontFace(titleFont.Font),
			TextSize = titleFont.FontSize,
			LineHeight = titleFont.LineHeight,
			TextColor3 = v.Color3,
			TextTransparency = v.Transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			[React.Tag] = if FFlagLuaAppAddTestIdsForArrow and props.testId then `data-testid=--{props.testId}` else nil,
		},
		Cryo.Dictionary.join(props.children or {}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, tokens.Size.Size_50),
				PaddingBottom = UDim.new(0, tokens.Size.Size_50),
			}),
		})
	)
end

local function useRenderLeft(data)
	local renderNavigation = data.renderNavigation
	local title = data.title
	local titleTestId = data.titleTestId
	local onMedia = data.onMedia
	local titleFontStyle = data.titleFontStyle
	local isTitleCentered = data.isTitleCentered
	local groupTransparencyLeft = data.groupTransparencyLeft

	return React.useCallback(function(p)
		return React.createElement(groupTransparencyLeft and "CanvasGroup" or "Frame", {
			BackgroundTransparency = 1,
			GroupTransparency = if groupTransparencyLeft then groupTransparencyLeft.transparency else nil,
			ref = if groupTransparencyLeft then groupTransparencyLeft.guiObjectRef else nil,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
		}, {
			ListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			Navigation = if renderNavigation then renderNavigation({ layoutOrder = 1 }) else nil,

			Title = if title and not isTitleCentered
				then React.createElement(BarTitle, {
					layoutOrder = 2,
					title = title,
					titleFont = titleFontStyle,
					onMedia = onMedia,
					testId = titleTestId,
				}, if p then p.children else nil)
				else nil,
		})
	end, { renderNavigation, title, titleTestId, titleFontStyle, groupTransparencyLeft, onMedia, isTitleCentered })
end

local function useRenderCenter(data)
	local renderCenter = data.renderCenter
	local title = data.title
	local titleTestId = data.titleTestId
	local onMedia = data.onMedia
	local titleFontStyle = data.titleFontStyle
	local isTitleCentered = data.isTitleCentered
	local groupTransparencyCenter = data.groupTransparencyCenter

	return React.useCallback(function()
		if renderCenter then
			return React.createElement(groupTransparencyCenter and "CanvasGroup" or "Frame", {
				BackgroundTransparency = 1,
				GroupTransparency = if groupTransparencyCenter then groupTransparencyCenter.transparency else nil,
				ref = if groupTransparencyCenter then groupTransparencyCenter.guiObjectRef else nil,
				BorderSizePixel = 0,
				Size = if defineFastFlag then UDim2.fromScale(1, 1) else nil,
				AutomaticSize = if defineFastFlag then nil else Enum.AutomaticSize.XY,
			}, { CenterContent = renderCenter() })
		end
		if title and isTitleCentered then
			return React.createElement(BarTitle, {
				title = title,
				titleFont = titleFontStyle,
				onMedia = onMedia,
				testId = titleTestId,
			})
		end
		return nil
	end, { renderCenter, title, titleTestId, titleFontStyle, isTitleCentered, onMedia, groupTransparencyCenter })
end

local function useRenderRight(data)
	local renderUserInfo = data.renderUserInfo
	local avatarActionIcon = data.avatarActionIcon
	local searchActionIcon = data.searchActionIcon
	local renderUtilities = data.renderUtilities
	local utilitiesGap = data.utilitiesGap
	local groupTransparencyRight = data.groupTransparencyRight

	return React.useCallback(
		function()
			return React.createElement(groupTransparencyRight and "CanvasGroup" or "Frame", {
				Size = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
				GroupTransparency = if groupTransparencyRight then groupTransparencyRight.transparency else nil,
				ref = if groupTransparencyRight then groupTransparencyRight.guiObjectRef else nil,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.X,
			}, {
				ListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = utilitiesGap,
				}),
				UserInfo = if renderUserInfo
					then renderUserInfo({
						layoutOrder = 1,
						itemsGap = utilitiesGap,
					})
					else nil,

				Avatar = if avatarActionIcon
					then React.createElement(UtilityActionIcon, {
						layoutOrder = 2,
						icon = avatarActionIcon.icon,
						iconColor = {},
						onActivated = avatarActionIcon.onActivated,
					})
					else nil,

				SearchIcon = if searchActionIcon
					then React.createElement(UtilityActionIcon, {
						layoutOrder = 3,
						icon = searchActionIcon.icon,
						onActivated = searchActionIcon.onActivated,
					})
					else nil,

				Utilities = if renderUtilities
					then renderUtilities({
						layoutOrder = 4,
						itemsGap = utilitiesGap,
					})
					else nil,
			})
		end,
		{ renderUserInfo, avatarActionIcon, searchActionIcon, renderUtilities, utilitiesGap, groupTransparencyRight }
	)
end

local function shouldRenderRight(data): boolean -- 1 equivalent call inferred from this helper
	local renderUserInfo = data.renderUserInfo
	local avatarActionIcon = data.avatarActionIcon
	local searchActionIcon = data.searchActionIcon
	local renderUtilities = data.renderUtilities

	if renderUserInfo or avatarActionIcon or searchActionIcon or renderUtilities then
		return true
	end
	return false
end

local function AppHeaderBarComponent(p)
	local joined = Cryo.Dictionary.join(v, p)

	local barHeight = joined.barHeight
	local zIndex = joined.zIndex
	local automaticHeight = joined.automaticHeight
	local groupTransparency = joined.groupTransparency
	local backgroundStyle = joined.backgroundStyle
	local hasDivider = joined.hasDivider
	local onMedia = joined.onMedia
	local onHeaderActivated = joined.onHeaderActivated

	local paddingLeft = joined.paddingLeft
	local paddingTop = joined.paddingTop
	local paddingRight = joined.paddingRight
	local paddingBottom = joined.paddingBottom
	local tag = joined.tag

	local renderLeft = useRenderLeft(joined)
	local renderCenter = useRenderCenter(joined)
	local renderRight = useRenderRight(joined)
	local result = shouldRenderRight(joined) -- inferred equivalent call

	local config = if FFlagEnableClassicThemeHeaderBackground then useClassicThemeHeaderBackgroundConfig() else nil

	local v2 = FFlagEnableClassicThemeHeaderBackground and joined.enableHeaderImageBackground and config ~= nil

	local callback
	local ref
	if FFlagEnableClassicThemeHeaderBackground then
		ref = React.useRef(nil)
		local guiObjectRef = if groupTransparency then groupTransparency.guiObjectRef else nil

		callback = React.useCallback(function(current)
			ref.current = current
			if type(guiObjectRef) == "function" then
				guiObjectRef(current)
			elseif guiObjectRef then
				guiObjectRef.current = current
			end
		end, { guiObjectRef })
	end

	return React.createElement(groupTransparency and "CanvasGroup" or "Frame", {
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = if groupTransparency then groupTransparency.transparency else nil,
		ref = if FFlagEnableClassicThemeHeaderBackground then callback
			elseif groupTransparency then groupTransparency.guiObjectRef
			else nil,
		AutomaticSize = Enum.AutomaticSize.Y,
		[React.Tag] = tag,
	}, {
		HeaderImageBackground = if v2
			then React.createElement(AppHeaderBarClassicThemeBackground, {
				config = config,
				containerRef = ref,
			})
			else nil,

		Bar = React.createElement(HeaderBar, {
			barHeight = barHeight,
			renderLeft = renderLeft,
			renderCenter = renderCenter,
			renderRight = if result then renderRight else nil,
			onHeaderActivated = onHeaderActivated,
			backgroundStyle = backgroundStyle,
			backgroundTransparency = if v2 then 1 else nil,
			isOnMedia = onMedia,
			automaticHeight = automaticHeight,
			paddingLeft = paddingLeft,
			paddingTop = paddingTop,
			paddingRight = paddingRight,
			paddingBottom = paddingBottom,
			zIndex = zIndex,
			hasDivider = hasDivider,
		}),
	})
end

return AppHeaderBarComponent