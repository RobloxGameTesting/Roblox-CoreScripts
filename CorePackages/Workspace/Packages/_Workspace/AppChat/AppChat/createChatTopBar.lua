local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local withLocalization = require(parent.Localization).withLocalization
local UIBlox = require(parent.UIBlox)
local withStyle = UIBlox.Style.withStyle
local AppNavBar = require(parent.AppNavBar)
local VisibilityControl = AppNavBar.VisibilityControl
local HeaderBarTitleLeftAligned = require(AppChat.Components.ChatConversation.HeaderBarTitleLeftAligned)
local SharedFlags = require(parent.SharedFlags)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagAlignSideSheetWindowCloseRight = SharedFlags.FFlagAlignSideSheetWindowCloseRight

local HeaderBar = UIBlox.App.Bar.HeaderBar
local AppHeaderBar = require(parent.AppHeaderBar)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local FFlagAppChatDomLocatorFoundationMigration = require(AppChat.Flags.FFlagAppChatDomLocatorFoundationMigration)
local createBackFunc = require(AppChat.Components.TopBar.createBackFunc)
local makeRightAlignedClose = require(AppChat.Components.TopBar.makeRightAlignedClose)
local ThemeBackground = require(parent.ThemeBackground)
local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local flyoutLeftHeader
if FlyoutSidePanelIXP.isFlyoutSidePanelEnabled() then
	flyoutLeftHeader = require(parent.FlyoutSidePanel).Components.FlyoutLeftHeader
end

local function noOpt()
	return nil
end

return function(data)
	local themeBackground = ThemeBackground.useThemeBackground()
	local screenProps = if FFlagAppIaScrollAway or FlyoutSidePanelIXP.isFlyoutSidePanelEnabled()
		then data.navigation.getScreenProps("isInExperience", false)
		else nil

	local screenProps2 = data.navigation.getScreenProps("topBarHeight", 0)

	local screenProps3 = data.navigation.getScreenProps("navigateToRootStack", nil)

	local screenProps4 =
		if FFlagAlignSideSheetWindowCloseRight then data.navigation.getScreenProps("wideMode", false) else nil

	local hasRenderCenter = data.shouldRenderCenter and data.renderCenter ~= nil
	local headerText = data.headerText or {}
	local makeBackButton = AppHeaderBar.makeBackButton

	local makeCloseButton = AppHeaderBar.makeCloseButton

	return withLocalization({
		headerText = headerText.shouldLocalize and headerText.raw or nil,
	})(function(p)
		local titleText = headerText.shouldLocalize and p.headerText or headerText.raw
		local renderRight, renderCenter, v

		if hasRenderCenter then
			titleText = ""

			renderRight = nil
			v = nil
			renderCenter = data.renderCenter
		else
			renderRight = function()
				return data.renderRight and not data.rightHidden and data.renderRight() or nil
			end

			renderCenter = nil

			local backFunc = createBackFunc({
				navigation = data.navigation,
				navigateToRootStack = screenProps3,
				isRoot = data.isRoot,
				closeInputBar = data.closeInputBar,
			})

			local function fn()
				backFunc()
			end

			if data.backButtonEnabled then
				v = makeBackButton(fn)
				if FFlagAppChatDomLocatorFoundationMigration and data.backButtonTestId then
					local fn2 = v
					v = function()
						return React.createElement(Foundation.View, {
							tag = "auto-xy",
							testId = data.backButtonTestId,
						}, { backButton = fn2() })
					end
				end
			elseif data.closeButtonEnabled and FFlagAlignSideSheetWindowCloseRight and not screenProps4 then
				renderRight = makeRightAlignedClose(renderRight, makeCloseButton(fn))
				v = noOpt
			elseif data.closeButtonEnabled then
				v = makeCloseButton(fn)
			else
				v = noOpt
			end
		end

		local flag = not data.backButtonEnabled and not hasRenderCenter

		if FlyoutSidePanelIXP.isFlyoutSidePanelEnabled() and not screenProps and flag and not data.conversationId then
			v = function()
				return Roact.createElement(flyoutLeftHeader, {
					titleText = titleText,
					isRobloxLogoEnabled = false,
					isFlyoutEntrypointEnabled = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled(),
					isAlternateEntryPointEnabled = FlyoutSidePanelIXP.isAlternateEntryPointEnabled(),
				})
			end
		end

		if data.shouldBoldHeader and v == noOpt then
			v = nil
		end

		local function fn()
			return Roact.createElement(HeaderBarTitleLeftAligned, {
				renderLeft = if v ~= noOpt then v else nil,
				renderRight = renderRight,
				titleText = titleText,
				conversationId = data.conversationId,
				navigateToChatDetails = data.navigateToChatDetails,
				ignoreRightMargin = data.rightPaddingOverride ~= nil,
			})
		end

		local udim = UDim.new(0, 12)
		local udim_2 = UDim.new(0, 12)
		if data.leftPaddingOverride ~= nil then
			udim = UDim.new(0, data.leftPaddingOverride)
		end
		if data.rightPaddingOverride ~= nil then
			udim_2 = UDim.new(0, data.rightPaddingOverride)
		end

		local mapped = if FFlagAppIaScrollAway and not screenProps and AppNavBar.getScrollAwayEnabled()
			then VisibilityControl.getHeaderBinding():map(function(value: number): UDim2
				local yOffset = (value - 1) * (screenProps2 + 36)
				return UDim2.new(0, 0, 0, yOffset)
			end)
			else nil

		local v2 = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled() and not screenProps and flag

		if screenProps3 then
			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, screenProps2),
				LayoutOrder = -1,
				ZIndex = if FFlagAppIaScrollAway then 2 else nil,
				Position = if FFlagAppIaScrollAway then mapped else nil,
			}, {
				BackgroundSlot =
					if themeBackground then Roact.createElement(ThemeBackground.ThemeBackgroundHeaderSlot) else nil,

				headerBar = withStyle(function(p)
					return Roact.createElement(HeaderBar, {
						title = if data.conversationId or v2 then nil else titleText,
						barHeight = screenProps2,
						renderLeft = if data.conversationId then nil else v,
						isSecondary = data.isSecondary,
						renderCenter = if data.conversationId then fn else renderCenter,
						renderRight = if data.conversationId then nil else renderRight,
						paddingLeft = udim,
						paddingRight = udim_2,
						isTitleCentered = not data.isTitleLeftAligned,
						contentPaddingRight = UDim.new(0, 0),
						backgroundTransparency = if themeBackground then 1
							elseif FFlagAppIaScrollAway and not screenProps and not data.isDialog then nil
							else p.Tokens.Color.None.Transparency,
					})
				end),
			})
		end
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, screenProps2),
			LayoutOrder = -1,
			ZIndex = if FFlagAppIaScrollAway then 2 else nil,
			Position = if FFlagAppIaScrollAway then mapped else nil,
		}, {
			BackgroundSlot =
				if themeBackground then Roact.createElement(ThemeBackground.ThemeBackgroundHeaderSlot) else nil,

			headerBar = withStyle(function(p)
				return Roact.createElement(HeaderBar, {
					title = if data.conversationId or v2 then nil else titleText,
					barHeight = screenProps2,
					renderLeft = if data.conversationId then nil else not flag and v or nil,
					isSecondary = data.isSecondary,
					renderCenter = if data.conversationId then fn else renderCenter,
					renderRight = if data.conversationId then nil else renderRight,
					paddingLeft = udim,
					paddingRight = udim_2,
					isTitleCentered = not data.isTitleLeftAligned,
					contentPaddingRight = UDim.new(0, 0),
					backgroundTransparency = if themeBackground then 1
						elseif FFlagAppIaScrollAway and not screenProps and not data.isDialog then nil
						else p.Tokens.Color.None.Transparency,
				})
			end),
		})
	end)
end