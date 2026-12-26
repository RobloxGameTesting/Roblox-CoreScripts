local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local Foundation = require(CorePackages.Packages.Foundation)
local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol).LinkingProtocol
local useLocalization = require(CorePackages.Workspace.Packages.Localization).Hooks.useLocalization

local BuildModeLaunch = require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.BuildModeLaunch)

local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local GetPlaytestModeStore = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon.GetPlaytestModeStore)

local ObservableValue = require(RobloxGui.Modules.Chrome.ChromeShared.Service.ChromeUtils).ObservableValue

local useIsPlaytestMode = require(RobloxGui.Modules.Chrome.ChromeShared.Hooks.useIsPlaytestMode)
local useObservableValue = require(RobloxGui.Modules.Chrome.ChromeShared.Hooks.useObservableValue)

local EducationalTooltip = Foundation.EducationalTooltip
local OverlayProvider = Foundation.OverlayProvider
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local ButtonVariant = Foundation.Enums.ButtonVariant

local FFlagEnableConsoleExpControls = require(CorePackages.Workspace.Packages.SharedFlags).FFlagEnableConsoleExpControls
local enabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()

local GamepadConnector =
	if FFlagEnableConsoleExpControls and enabled then require(script.Parent.Parent.GamepadConnector) else nil

local defineFastFlag = game:DefineFastFlag("PlaytestModeTooltipExcludeBuildMode", false)
local FFlagPlaytestModeTooltipOncePerWeek = require(CorePackages.Workspace.Packages.SharedFlags).FFlagPlaytestModeTooltipOncePerWeek
local FFlagPlaytestModeTooltipOnlyPrivateTesters = require(CorePackages.Workspace.Packages.SharedFlags).FFlagPlaytestModeTooltipOnlyPrivateTesters

local defineFastString = game:DefineFastString(
	"PlaytestModeTooltipLearnMoreUrl",
	"https://about.roblox.com/community-standards"
)
local displayOrder = game:DefineFastInt("PlaytestModeTooltipDisplayOrder", -1)

local flag = false
local flag2 = false
local observableValue = ObservableValue.new(false)

local function getCanShow(anchorRef, observableValue: boolean?, isPlaytestMode: boolean, signalState: boolean?): boolean
	if FFlagPlaytestModeTooltipOncePerWeek and not isPlaytestMode then
		return false
	end

	if FFlagPlaytestModeTooltipOnlyPrivateTesters and signalState ~= true then
		return false
	end

	if defineFastFlag and BuildModeLaunch:hasBuildMode() then
		return false
	end

	if FFlagPlaytestModeTooltipOncePerWeek then
		if not flag2 and not GetPlaytestModeStore(false).getHasTooltipCooldownExpired() then
			return false
		end
	elseif flag then
		return false
	end

	return anchorRef ~= nil and anchorRef.current ~= nil and observableValue ~= false
end

local function PlaytestModeTooltip(props)
	local localization = useLocalization(if FFlagPlaytestModeTooltipOnlyPrivateTesters then {
		title = "CoreScripts.FTUX.Heading.YouAreAnEarlyTester",
		text = "CoreScripts.FTUX.Description.WhiteMenuPreviewing",
		continueText = "CommonUI.Features.Action.OK",
		learnMoreText = "CommonUI.Features.Action.ViewDetails",
	} else {
		title = "CoreScripts.FTUX.Heading.ReadyToPlaytest",
		text = "CoreScripts.FTUX.Description.WhiteMenuPlaytestMode",
		continueText = "CommonUI.Features.Action.Continue",
		learnMoreText = "CommonUI.Features.Action.LearnMore",
	})

	local isPlaytestMode = useIsPlaytestMode()

	local signalState
	if FFlagPlaytestModeTooltipOnlyPrivateTesters then
		signalState = SignalsReact.useSignalState(GetPlaytestModeStore(false).getIsPrivatePlaytester)
	end
	local observableValue2 = useObservableValue(
		if GamepadConnector == nil then observableValue else GamepadConnector:getShowTopBar()
	)

	local state, setState = React.useState(getCanShow(
		props.anchorRef,
		observableValue2,
		isPlaytestMode,
		signalState
	))

	if FFlagPlaytestModeTooltipOncePerWeek then
		React.useEffect(function()
			if state and not flag2 then
				flag2 = true
				GetPlaytestModeStore(false).markTooltipSeen()
			end
		end, { state })
	end

	local callback = React.useCallback(function()
		if FFlagPlaytestModeTooltipOncePerWeek then
			flag2 = false
		else
			flag = true
		end
		setState(false)
	end, {})

	local onActivated = React.useCallback(function()
		LinkingProtocol.default:openURL(defineFastString)
		callback()
	end, { callback })

	React.useEffect(function()
		setState(getCanShow(
			props.anchorRef,
			observableValue2,
			isPlaytestMode,
			signalState
		))
	end, {
		props.anchorRef,
		observableValue2,
		if FFlagPlaytestModeTooltipOncePerWeek then isPlaytestMode else nil,
		if FFlagPlaytestModeTooltipOnlyPrivateTesters then signalState else nil,
	})

	React.useEffect(function()
		if state and not observableValue2 then
			callback()
		end
	end, { state, observableValue2 })

	React.useEffect(function()
		local connection = SettingsShowSignal:connect(function(flag)
			if flag then
				callback()
			end
		end)

		return function()
			connection:Disconnect()
		end
	end, { callback })

	if not ((FFlagPlaytestModeTooltipOncePerWeek or not flag and isPlaytestMode) and state) then
		return nil
	end

	return React.createElement(OverlayProvider, { DisplayOrder = displayOrder }, {
		Tooltip = React.createElement(EducationalTooltip, {
			anchorRef = props.anchorRef,
			title = localization.title,
			text = localization.text,
			side = PopoverSide.Bottom,
			align = PopoverAlign.Start,
			isOpen = true,
			onClose = callback,
			actions = {
				{
					text = localization.continueText,
					variant = ButtonVariant.Emphasis,
					onActivated = callback,
				},
				{
					text = localization.learnMoreText,
					variant = ButtonVariant.Standard,
					onActivated = onActivated,
				},
			},
		}),
	})
end

return React.memo(PlaytestModeTooltip)