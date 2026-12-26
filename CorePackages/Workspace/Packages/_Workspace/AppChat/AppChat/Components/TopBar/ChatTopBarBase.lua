local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FFlagAppChatFoundationHeaderBar = require(AppChat.Flags.FFlagAppChatFoundationHeaderBar)

local FFlagAppChatFoundationHeaderBarPageMarginInset = require(AppChat.Flags.FFlagAppChatFoundationHeaderBarPageMarginInset)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local createBackFunc = require(script.Parent.createBackFunc)
local makeRightAlignedClose = require(script.Parent.makeRightAlignedClose)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagAlignSideSheetWindowCloseRight = SharedFlags.FFlagAlignSideSheetWindowCloseRight

local HeaderBar = UIBlox.App.Bar.HeaderBar
local headerBar = Foundation.HeaderBar
local AppHeaderBar = require(parent.AppHeaderBar)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local SignalsReact = require(parent.SignalsReact)
local ThemeBackground = require(parent.ThemeBackground)

local useSignalState = SignalsReact.useSignalState

local function noOp()
	return nil
end

local function createFoundationTitle(text: string?, shouldBoldHeader: boolean?, isTitleLeftAligned: boolean?)
	if not text or text == "" then
		return nil
	end

	return React.createElement(Foundation.Text, {
		Text = text,
		LayoutOrder = 1,
		tag = {
			["auto-xy text-no-wrap text-truncate-end content-emphasis"] = true,
			["text-heading-large"] = shouldBoldHeader == true,
			["text-heading-medium"] = not shouldBoldHeader,

			shrink = not isTitleLeftAligned,
		},
	})
end

local function resolveSideRenderers(props, data)
	local v = if props.renderRight then props.renderRight else noOp

	if data.renderCenter then
		return nil, nil
	end

	if props.renderLeft then
		return props.renderLeft, v
	end

	local backFunc = createBackFunc(data.backFuncParams)

	if data.backButtonEnabled then
		return data.makeBackButton(backFunc), v
	end

	if data.closeButtonEnabled and not data.wideMode then
		return nil, makeRightAlignedClose(props.renderRight, data.makeCloseButton(backFunc))
	end
	if data.closeButtonEnabled then
		return data.makeCloseButton(backFunc), v
	end
	return noOp, v
end

local function ChatTopBarBase(props)
	React.useEffect(function()
		if FFlagAppChatPerfTracking then
			AppChatPerfTracker.finish(AppChatPerfTracker.Events.TopBarRenderInterval)
		end
	end, {})

	local screenName = props.screenName
	local navigation = props.navigation

	local topBarStore = GetTopBarStore(false)
	local screenTopBar = topBarStore.getScreenTopBar(screenName)
	local signalState = useSignalState(screenTopBar)

	local screenProps = if FFlagAppIaScrollAway then navigation.getScreenProps("isInExperience", false) else nil
	local screenProps2 = navigation.getScreenProps("topBarHeight", 0)
	local screenProps3 = navigation.getScreenProps("navigateToRootStack", nil)
	local screenProps4
	if FFlagAlignSideSheetWindowCloseRight then
		screenProps4 = navigation.getScreenProps("wideMode", false)
	end

	local headerText = signalState.headerText or {}
	local backButtonEnabled = signalState.backButtonEnabled
	local closeButtonEnabled = signalState.closeButtonEnabled
	local isRoot = signalState.isRoot
	local shouldBoldHeader = signalState.shouldBoldHeader
	local isTitleLeftAligned = signalState.isTitleLeftAligned
	local leftPaddingOverride = signalState.leftPaddingOverride
	local rightPaddingOverride = signalState.rightPaddingOverride
	local closeInputBar = signalState.closeInputBar
	local isSecondary = signalState.isSecondary

	local makeBackButton = AppHeaderBar.makeBackButton
	local makeCloseButton = AppHeaderBar.makeCloseButton

	local localization = useLocalization({
		headerText = headerText.shouldLocalize and headerText.raw or nil,
	})
	local v = headerText.shouldLocalize and localization.headerText or headerText.raw or ""

	local style = useStyle()
	local tokens = useTokens()

	local renderCenter = if props.renderCenter then props.renderCenter else nil
	local v2, renderRight

	if FFlagAlignSideSheetWindowCloseRight then
		v2, renderRight = resolveSideRenderers(props, {
			renderCenter = renderCenter,
			backButtonEnabled = backButtonEnabled,
			closeButtonEnabled = closeButtonEnabled,
			wideMode = screenProps4,
			backFuncParams = {
				navigation = navigation,
				navigateToRootStack = screenProps3,
				isRoot = isRoot,
				closeInputBar = closeInputBar,
			},
			makeBackButton = makeBackButton,
			makeCloseButton = makeCloseButton,
		})
	else
		renderRight = if props.renderRight then props.renderRight else noOp

		if renderCenter then
			renderRight = nil
		end

		if renderCenter then
			v2 = nil
		elseif props.renderLeft then
			v2 = props.renderLeft
		else
			local backFunc = createBackFunc({
				navigation = navigation,
				navigateToRootStack = screenProps3,
				isRoot = isRoot,
				closeInputBar = closeInputBar,
			})

			if backButtonEnabled then
				v2 = makeBackButton(backFunc)
			elseif closeButtonEnabled then
				v2 = makeCloseButton(backFunc)
			else
				v2 = noOp
			end
		end
	end

	local flag = not backButtonEnabled and not closeButtonEnabled and renderCenter == nil
	if shouldBoldHeader and v2 == noOp then
		v2 = nil
	end

	local medium = tokens.Padding.Medium
	local udim = UDim.new(0, if leftPaddingOverride ~= nil then leftPaddingOverride else medium)
	local udim_2 = UDim.new(0, if rightPaddingOverride ~= nil then rightPaddingOverride else medium)

	local mapped = if FFlagAppIaScrollAway and not screenProps and AppNavBar.getScrollAwayEnabled()
		then VisibilityControl.getHeaderBinding():map(function(value: number): UDim2
			local yOffset = (value - 1) * (screenProps2 + 36)
			return UDim2.new(0, 0, 0, yOffset)
		end)
		else nil

	local renderLeft
	if renderCenter then
		renderLeft = nil
	elseif props.renderLeft or screenProps3 then
		renderLeft = v2
	else
		renderLeft = not flag and v2 or nil
	end

	local title = if renderCenter or props.hideTitle then nil else v
	local themeBackground = ThemeBackground.useThemeBackground()

	if FFlagAppChatFoundationHeaderBar then
		local foundationTitle = createFoundationTitle(title, shouldBoldHeader, isTitleLeftAligned)
		local leftContent = if renderLeft then renderLeft() else nil
		local title2 = if isTitleLeftAligned then foundationTitle else nil

		local centerContent
		if renderCenter then
			centerContent = renderCenter()
		elseif isTitleLeftAligned then
			centerContent = nil
		else
			centerContent = foundationTitle
		end
		local rightContent = if renderRight then renderRight() else nil
		local bgsurface0 = themeBackground == nil and FFlagAppIaScrollAway and not screenProps

		local headerBar2 = React.createElement(headerBar.Root, {
			hasBackground = bgsurface0 and not FFlagAppChatFoundationHeaderBarPageMarginInset,
		}, {
			Leading = if leftContent or title2
				then React.createElement(headerBar.Leading, nil, {
					leftContent = leftContent,
					title = title2,
				})
				else nil,

			Content = if centerContent
				then React.createElement(headerBar.Content, nil, { centerContent = centerContent })
				else nil,

			Trailing = if rightContent
				then React.createElement(headerBar.Trailing, nil, { rightContent = rightContent })
				else nil,
		})

		local headerBarInset
		if FFlagAppChatFoundationHeaderBarPageMarginInset then
			local xOffset = udim.Offset - medium
			local difference = udim_2.Offset - medium
			headerBarInset = React.createElement(Foundation.View, {
				Position = UDim2.fromOffset(xOffset, 0),
				Size = UDim2.new(1, -(xOffset + difference), 1, 0),
			}, { headerBar = headerBar2 })
		end

		return React.createElement(Foundation.View, {
			tag = if FFlagAppChatFoundationHeaderBarPageMarginInset then { ["bg-surface-0"] = bgsurface0 } else nil,
			Size = UDim2.new(1, 0, 0, screenProps2),
			LayoutOrder = -1,
			ZIndex = if FFlagAppIaScrollAway then 2 else nil,
			Position = if FFlagAppIaScrollAway then mapped else nil,
		}, {
			BackgroundSlot =
				if themeBackground then React.createElement(ThemeBackground.ThemeBackgroundHeaderSlot) else nil,

			headerBar = if headerBarInset then nil else headerBar2,
			headerBarInset = headerBarInset,
		})
	end

	return React.createElement(Foundation.View, {
		tag = "size-full-0",
		Size = UDim2.new(1, 0, 0, screenProps2),
		LayoutOrder = -1,
		ZIndex = if FFlagAppIaScrollAway then 2 else nil,
		Position = if FFlagAppIaScrollAway then mapped else nil,
	}, {
		BackgroundSlot = if themeBackground then React.createElement(ThemeBackground.ThemeBackgroundHeaderSlot) else nil,

		headerBar = React.createElement(HeaderBar, {
			title = title,
			barHeight = screenProps2,
			renderLeft = renderLeft,
			isSecondary = isSecondary,
			renderCenter = renderCenter,
			renderRight = renderRight,
			paddingLeft = udim,
			paddingRight = udim_2,
			isTitleCentered = not isTitleLeftAligned,
			contentPaddingRight = UDim.new(0, 0),
			backgroundTransparency = if themeBackground then 1
				elseif FFlagAppIaScrollAway and not screenProps then nil
				else style.Tokens.Color.None.Transparency,
		}),
	})
end

return ChatTopBarBase