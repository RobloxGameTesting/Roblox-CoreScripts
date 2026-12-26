local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Foundation = require(parent.Foundation)
local PeopleService = require(parent.PeopleService)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local PersonButton = require(PeopleReactView.Components.Buttons.PersonButton)
local MuteVolumeButton = require(PeopleReactView.Components.Buttons.MuteVolumeButton)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useSignalState = SignalsReact.useSignalState
local PersonButtonConfigs = require(PeopleReactView.Configs.PersonButtonConfigs)
local PeoplePageLayoutContext = require(PeopleReactView.PeoplePageLayoutContext)
local SideSheetFocusContext = require(PeopleReactView.SideSheetFocusContext)
local getPersonButtonRowSelectionBehaviorLeft = require(PeopleReactView.Utils.getPersonButtonRowSelectionBehaviorLeft)

local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout
local FFlagVoiceVolumeControlsPerUserPlayerListButton = Flags.FFlagVoiceVolumeControlsPerUserPlayerListButton
local FFlagSideSheetOpenPeoplePage = require(parent.SharedFlags).FFlagSideSheetOpenPeoplePage
local FFlagPeopleListButtonOverflow = require(PeopleReactView.Flags.FFlagPeopleListButtonOverflow)

local function MemoizedButton(props)
	local config = props.config

	local v = if GetFFlagAddPeoplePageCardLayout()
		then React.useMemo(function()
			return PeopleService.getService("Constants")
		end, {})
		else nil

	local onMount = React.useCallback(function(p)
		props.onButtonMount(p, props.buttonId)
	end, { props.onButtonMount })

	local v2 = if GetFFlagAddPeoplePageCardLayout()
		then React.useCallback(function()
			if config.id == v.PERSON_BUTTONS.BLOCK_PLAYER then
				config.onActivated("ingame_menu")
			elseif config.id == v.PERSON_BUTTONS.REPORT_PLAYER then
				config.onActivated("MenuPlayerList")
			else
				config.onActivated(v.ANALYTICS.ENTRY_POINT.PEOPLE_LIST)
			end
		end, { config.id, config.onActivated })
		else nil

	return React.useMemo(function()
		return React.createElement(PersonButton, {
			text = config.text,
			icon = {
				on = config.onIcon,
				off = config.offIcon,
			},
			animatedIcon = config.animatedIcon,
			buttonState = config.buttonState,
			LayoutOrder = config.layoutOrder,
			onActivated = if GetFFlagAddPeoplePageCardLayout() then v2 else config.onActivated,
			isGrayedOut = config.isGrayedOut,
			isDisabled = config.isDisabled,
			isBuilderIcon = config.isBuilderIcon,
			buttonVariant = config.buttonVariant,
			onMount = onMount,
		})
	end, {
		config.text,
		config.onIcon,
		config.offIcon,
		config.animatedIcon,
		config.buttonState,
		config.layoutOrder,
		config.onActivated,
		config.isGrayedOut,
		config.isDisabled,
		config.isBuilderIcon,
		config.buttonVariant,
		onMount,
	})
end

return function(p)
	local peoplePageLayout = React.useContext(PeoplePageLayoutContext)
	local personButtonConfigs = PersonButtonConfigs(
		p.userId,
		if FFlagPeopleListButtonOverflow then peoplePageLayout.isCompact else false
	)
	local deviceOrientation = useDeviceOrientation()
	local isPortrait = deviceOrientation == RobloxAppEnums.DeviceOrientationMode.Portrait
	local gapsmall = isPortrait or FFlagPeopleListButtonOverflow and peoplePageLayout.isCompact

	local FocusNavigationService = React.useMemo(function()
		return PeopleService.getService("FocusNavigationService")
	end, {})

	local v = if FFlagVoiceVolumeControlsPerUserPlayerListButton
		then React.useMemo(function()
			return PeopleService.getService("Constants")
		end, {})
		else nil

	local v2 = if FFlagVoiceVolumeControlsPerUserPlayerListButton
		then React.useMemo(function()
			return PeopleService.getService("PeopleVoiceChatStore")
		end, {})
		else nil

	local signalState =
		if FFlagVoiceVolumeControlsPerUserPlayerListButton then useSignalState(v2.getShowVolumeControl) else false

	local ref = React.useRef({})

	local onButtonMount = React.useCallback(function(p, key: string)
		if p then
			ref.current[key] = p
		else
			ref.current[key] = nil
		end
	end, {})

	local text = React.useMemo(function(): string
		local list = {}
		if GetFFlagAddPeoplePageCardLayout() then
			for _, personButtonConfig in personButtonConfigs do
				if personButtonConfig.shouldShow() then
					table.insert(list, personButtonConfig.id)
				end
			end
		else
			for _, personButtonConfig in ipairs(personButtonConfigs) do
				if personButtonConfig.shouldShow() then
					table.insert(list, personButtonConfig.id)
				end
			end
		end
		table.sort(list)
		return table.concat(list, ",")
	end, { personButtonConfigs })

	React.useEffect(
		function()
			local list = {}

			if FFlagVoiceVolumeControlsPerUserPlayerListButton then
				local function appendVisibleConfig(personButtonConfig) -- 2 equivalent calls inferred from this helper
					if not personButtonConfig.shouldShow() then
						return
					end

					local entry = ref.current[personButtonConfig.id]
					if entry then
						table.insert(list, entry)
					end
					if signalState and personButtonConfig.id == v.PERSON_BUTTONS.MUTE_PLAYER then
						local entry2 = ref.current[personButtonConfig.id .. "_volume"]
						if entry2 then
							table.insert(list, entry2)
						end
					end
				end

				if GetFFlagAddPeoplePageCardLayout() then
					for _, personButtonConfig in personButtonConfigs do
						appendVisibleConfig(personButtonConfig) -- inferred equivalent call
					end
				else
					for _, personButtonConfig in ipairs(personButtonConfigs) do
						appendVisibleConfig(personButtonConfig) -- inferred equivalent call
					end
				end
			elseif GetFFlagAddPeoplePageCardLayout() then
				for _, personButtonConfig in personButtonConfigs do
					if personButtonConfig.shouldShow() then
						local entry = ref.current[personButtonConfig.id]
						if entry then
							table.insert(list, entry)
						end
					end
				end
			else
				for _, personButtonConfig in ipairs(personButtonConfigs) do
					if personButtonConfig.shouldShow() then
						local entry = ref.current[personButtonConfig.id]
						if entry then
							table.insert(list, entry)
						end
					end
				end
			end

			if #list > 0 then
				table.sort(list, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)

				local index = p.index or 0
				FocusNavigationService.registerButtonRow(p.userId, list, index)
			end
		end,
		if FFlagVoiceVolumeControlsPerUserPlayerListButton then {
			p.userId,
			p.index,
			FocusNavigationService,
			text,
			signalState,
		} else {
			p.userId,
			p.index,
			FocusNavigationService,
			text,
		}
	)

	React.useEffect(function()
		return function()
			FocusNavigationService.handlePersonRemoved(p.userId)
			FocusNavigationService.unregisterButtonRow(p.userId)
		end
	end, { p.userId, FocusNavigationService })

	local selectablePlatformButton = React.useMemo(function()
		return FocusNavigationService.hasSelectablePlatformButton(p.userId)
	end, { p.userId, FocusNavigationService })

	local sideSheetFocus = if FFlagSideSheetOpenPeoplePage then React.useContext(SideSheetFocusContext) else false

	local selectionBehaviorLeft = React.useMemo(function()
		if FFlagSideSheetOpenPeoplePage then
			return getPersonButtonRowSelectionBehaviorLeft(selectablePlatformButton, sideSheetFocus)
		end

		return if selectablePlatformButton then Enum.SelectionBehavior.Escape else Enum.SelectionBehavior.Stop
	end, { sideSheetFocus, selectablePlatformButton })

	local result = React.useMemo(function(): boolean
		if GetFFlagAddPeoplePageCardLayout() then
			for _, personButtonConfig in personButtonConfigs do
				if personButtonConfig.shouldShow() then
					return true
				end
			end
		else
			for _, personButtonConfig in ipairs(personButtonConfigs) do
				if personButtonConfig.shouldShow() then
					return true
				end
			end
		end
		return false
	end, { personButtonConfigs })

	if not result then
		return nil
	end

	local children = {}
	if GetFFlagAddPeoplePageCardLayout() then
		for _, config in personButtonConfigs do
			if config.shouldShow() then
				if
					FFlagVoiceVolumeControlsPerUserPlayerListButton
					and signalState
					and config.id == v.PERSON_BUTTONS.MUTE_PLAYER
				then
					table.insert(
						children,
						React.createElement(MuteVolumeButton, {
							key = config.id,
							config = config,
							userId = p.userId,
							entryPoint = v.ANALYTICS.ENTRY_POINT.PEOPLE_LIST,
							muteButtonName = config.id,
							volumeButtonName = config.id .. "_volume",
							onButtonMount = onButtonMount,
						})
					)
				else
					table.insert(
						children,
						React.createElement(MemoizedButton, {
							key = config.id,
							config = config,
							buttonId = config.id,
							onButtonMount = onButtonMount,
						})
					)
				end
			end
		end
	else
		for _, config in ipairs(personButtonConfigs) do
			if config.shouldShow() then
				if
					FFlagVoiceVolumeControlsPerUserPlayerListButton
					and signalState
					and config.id == v.PERSON_BUTTONS.MUTE_PLAYER
				then
					table.insert(
						children,
						React.createElement(MuteVolumeButton, {
							key = config.id,
							config = config,
							userId = p.userId,
							entryPoint = v.ANALYTICS.ENTRY_POINT.PEOPLE_LIST,
							muteButtonName = config.id,
							volumeButtonName = config.id .. "_volume",
							onButtonMount = onButtonMount,
						})
					)
				else
					table.insert(
						children,
						React.createElement(MemoizedButton, {
							key = config.id,
							config = config,
							buttonId = config.id,
							onButtonMount = onButtonMount,
						})
					)
				end
			end
		end
	end

	return React.createElement(View, {
		tag = {
			["auto-xy row"] = true,
			["gap-small"] = gapsmall,
			["gap-medium"] = not gapsmall,
		},
		LayoutOrder = 1,
		selectionGroup = {
			SelectionBehaviorLeft = selectionBehaviorLeft,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		},
	}, children)
end