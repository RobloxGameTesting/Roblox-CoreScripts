local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local PeopleService = require(parent.PeopleService)

local View = Foundation.View
local CoreButton = require(PeopleReactView.Components.Buttons.CoreButton)
local CoreButtonConfigs = require(PeopleReactView.Configs.CoreButtonConfigs)

local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local function MemoizedButton(props)
	local config = props.config

	local onMount = React.useCallback(function(p)
		props.onButtonMount(p, config.id)
		if p and config.onMount then
			config.onMount()
		end
	end, { config.onMount, props.onButtonMount, config.id })

	return React.useMemo(function()
		return React.createElement(CoreButton, {
			text = config.text,
			icon = {
				on = config.onIcon,
				off = config.offIcon,
			},
			animatedIcon = config.animatedIcon,
			buttonState = config.buttonState,
			isNewIcon = config.isNewIcon,
			LayoutOrder = config.layoutOrder,
			onActivated = config.onActivated,
			onMount = onMount,
		})
	end, {
		config.text,
		config.onIcon,
		config.offIcon,
		config.animatedIcon,
		config.buttonState,
		config.isNewIcon,
		config.layoutOrder,
		config.onActivated,
		onMount,
	})
end

return function(props)
	local coreButtonConfigs = CoreButtonConfigs(props.chromeEnabled, props.buttonActivatedTable)

	local FocusNavigationService = React.useMemo(function()
		return PeopleService.getService("FocusNavigationService")
	end, {})

	local ref = React.useRef(nil)
	local ref2 = React.useRef({})

	local onButtonMount = React.useCallback(function(p, key: string)
		if p then
			ref2.current[key] = p
		else
			ref2.current[key] = nil
		end
	end, {})

	local ref3 = React.useCallback(function(current)
		ref.current = current

		if current then
			local function fn()
				local hubRef = PeopleService.getService("SettingsHubService").hubRef()

				if hubRef and hubRef.ScrollToFrame and ref.current then
					hubRef:ScrollToFrame(ref.current, true)
				end
			end

			FocusNavigationService.registerScrollCallback(-1, fn)
		end
	end, { FocusNavigationService })

	local text = React.useMemo(function(): string
		local list = {}
		for _, coreButtonConfig in ipairs(coreButtonConfigs) do
			if coreButtonConfig.shouldShow() then
				table.insert(list, coreButtonConfig.id)
			end
		end
		table.sort(list)
		return table.concat(list, ",")
	end, { coreButtonConfigs })

	React.useEffect(function()
		local list = {}
		for _, coreButtonConfig in ipairs(coreButtonConfigs) do
			if coreButtonConfig.shouldShow() then
				local entry = ref2.current[coreButtonConfig.id]
				if entry then
					table.insert(list, entry)
				end
			end
		end

		if #list > 0 then
			table.sort(list, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)

			FocusNavigationService.registerButtonRow(-1, list, 0)
		end
	end, { FocusNavigationService, text })

	React.useEffect(function()
		return function()
			FocusNavigationService.unregisterScrollCallback(-1)
			FocusNavigationService.unregisterButtonRow(-1)
		end
	end, { FocusNavigationService })

	local children = React.useMemo(function()
		local children = {}

		for _, config in ipairs(coreButtonConfigs) do
			if config.shouldShow() then
				table.insert(
					children,
					React.createElement(MemoizedButton, {
						key = config.id,
						config = config,
						onButtonMount = onButtonMount,
					})
				)
			end
		end

		return children
	end, { coreButtonConfigs, onButtonMount })

	if #children == 0 then
		return nil
	end

	local function getButtonElements() -- 1 equivalent call inferred from this helper
		local children2 = {}
		for i, child in ipairs(children) do
			children2["Button" .. i] = child
		end
		return children2
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-y row gap-large",
		LayoutOrder = if GetFFlagAddPeoplePageCardLayout() then props.LayoutOrder else 1,
		ref = ref3,
	}, { getButtonElements() }) -- inferred equivalent call
end