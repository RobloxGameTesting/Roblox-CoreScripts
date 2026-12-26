local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local RobloxAppEnums = require(parent2.RobloxAppEnums)
local RobloxAppHooks = require(parent2.RobloxAppHooks)
local Foundation = require(parent2.Foundation)
local PeopleService = require(parent2.PeopleService)
local SwitchServer = require(parent2.SwitchServer)

local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useGetPeopleService = require(parent.Hooks.useGetPeopleService)
local useScrollingFrameStore = require(parent.Hooks.useScrollingFrameStore)
local usePeopleWindowWidth = require(parent.Hooks.usePeopleWindowWidth)

local View = Foundation.View

local PeopleList = require(parent.Components.PeopleList)
local PeopleCards = require(parent.Components.PeopleCards)
local CoreButtonRow = require(parent.Components.CoreButtonRow)
local MenuButtonsWrapper = require(parent.Components.MenuButtonsWrapper)
local TitleBar = require(parent.Components.TitleBar)

local Constants = require(parent.Constants)
local isPeoplePageCompact = require(parent.Utils.isPeoplePageCompact)
local PeoplePageLayoutContext = require(parent.PeoplePageLayoutContext)

local gameSettings = UserSettings().GameSettings

local SwitchServerConfirmation = SwitchServer.SwitchServerConfirmation
local SwitchServerTelemetry = SwitchServer.SwitchServerTelemetry

local SharedFlags = require(parent2.SharedFlags)
local isSideSheetEnabled = require(parent2.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local FFlagPeopleTabSkipSwitchServerInSideSheet = require(parent.Flags.FFlagPeopleTabSkipSwitchServerInSideSheet)
local FFlagSideSheetOpenPeoplePage = SharedFlags.FFlagSideSheetOpenPeoplePage
local FFlagPeopleListButtonOverflow = require(parent.Flags.FFlagPeopleListButtonOverflow)
local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local v = FFlagPeopleTabSkipSwitchServerInSideSheet and isSideSheetEnabled

local function _createPageView(props)
	local PeopleAnalyticsManager =
		if GetFFlagAddPeoplePageCardLayout() then useGetPeopleService("PeopleAnalyticsManager") else nil

	local v2 = if GetFFlagAddPeoplePageCardLayout()
		then useGetPeopleService("PeopleBlockingModalManager")
		else React.useMemo(function()
			return PeopleService.getService("PeopleBlockingModalManager")
		end, {})

	local modalManager = React.useMemo(function()
		return v2.getModalManager(props.blockingModalScreen, props.blockingFlags)
	end, { v2, props.blockingModalScreen, props.blockingFlags })

	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait

	local v3
	local peoplePageCompact = false
	if FFlagPeopleListButtonOverflow then
		local peopleWindowWidth, v4 = usePeopleWindowWidth()
		v3 = v4
		peoplePageCompact = isPeoplePageCompact(peopleWindowWidth)
	end

	local value = if FFlagPeopleListButtonOverflow
		then React.useMemo(function()
			return { isCompact = peoplePageCompact }
		end, { peoplePageCompact })
		else nil

	local state, setState
	if GetFFlagAddPeoplePageCardLayout() then
		state, setState = React.useState(gameSettings.PeoplePageLayout)
	end

	local state2, setState2 = React.useState(false)

	local scrollingFrameStore = useScrollingFrameStore(props.scrollingFrame)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		scrollingFrameStore.setCanvasPositionYOffset(-guiObject.AbsoluteSize.Y)
	end, { scrollingFrameStore })

	local setLayout = if GetFFlagAddPeoplePageCardLayout()
		then React.useCallback(function(p)
			PeopleAnalyticsManager:trackPeoplePageLayoutChanged(p)
			setState(p)
		end, {})
		else nil

	local element
	if state == Enum.PeoplePageLayout.Card then
		element = React.createElement(PeopleCards, {
			getUniversesExposedTo = props.getUniversesExposedTo,
			addUniverseToExposureList = props.addUniverseToExposureList,
			minimumCardWidth = if FFlagSideSheetOpenPeoplePage then props.minimumCardWidth else nil,
			scrollingFrameStore = if props.scrollingFrame then scrollingFrameStore else nil,
			LayoutOrder = 3,
		})
	else
		element = React.createElement(PeopleList, {
			scrollingFrameStore = if props.scrollingFrame then scrollingFrameStore else nil,
			LayoutOrder = 3,
		})
	end

	React.useEffect(function()
		setState2(true)
	end, {})

	local state3, setState3
	if FFlagShowSwitchServerButton and not v then
		state3, setState3 = React.useState(false)
	end

	local peopleHeader = React.createElement(View, {
		tag = "size-full-0 auto-y col gap-large padding-bottom-large",
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		LayoutOrder = 1,
	}, {
		MenuButtonsWrapper = if isSideSheetEnabled then nil else React.createElement(MenuButtonsWrapper),
		CoreButtonRow = React.createElement(CoreButtonRow, {
			chromeEnabled = props.chromeEnabled,
			LayoutOrder = if GetFFlagAddPeoplePageCardLayout() then 1 else nil,
			buttonActivatedTable = if FFlagShowSwitchServerButton and not v
				then {
					[Constants.PEOPLEPAGE.BUTTON_ACTIVATED_TABLE_KEYS.SWITCH_SERVER] = function()
						SwitchServerTelemetry.sendSwitchServerButtonActions({ event_type = "click" })
						setState3(true)
					end,
				}
				else nil,
		}),

		TitleBar = if GetFFlagAddPeoplePageCardLayout()
			then React.createElement(TitleBar, {
				layout = state,
				setLayout = setLayout,
				LayoutOrder = 2,
			})
			else nil,
	})

	local page = React.createElement(View, {
		tag = {
			["size-full col padding-bottom-small"] = true,
			["padding-x-medium"] = not isPortrait,
		},
		ref = if FFlagPeopleListButtonOverflow then v3 else nil,
		testId = "mainView",
	}, {
		PeopleHeader = peopleHeader,
		People = if state2
			then (if GetFFlagAddPeoplePageCardLayout() then element else React.createElement(PeopleList, {
				scrollingFrameStore = if props.scrollingFrame then scrollingFrameStore else nil,
			}))
			else nil,

		BlockingModalManager = React.createElement(modalManager),
		SwitchServerConfirmation = if FFlagShowSwitchServerButton and not v and state3
			then React.createElement(SwitchServerConfirmation, {
				setSwitchServerConfirmationOpen = setState3,
			})
			else nil,
	})

	if FFlagPeopleListButtonOverflow then
		return React.createElement(PeoplePageLayoutContext.Provider, { value = value }, {
			Page = page,
		})
	end

	return page
end

return _createPageView