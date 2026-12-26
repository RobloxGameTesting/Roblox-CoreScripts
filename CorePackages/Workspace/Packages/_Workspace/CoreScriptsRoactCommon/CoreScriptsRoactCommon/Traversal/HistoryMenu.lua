local CoreScriptsRoactCommon = script:FindFirstAncestor("CoreScriptsRoactCommon")
local parent = CoreScriptsRoactCommon.Parent

local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local Constants = require(script.Parent.Constants)
local TraversalTelemetry = require(script.Parent.TraversalTelemetry)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local Menu = Foundation.Menu
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local View = Foundation.View
local useLocalization = Localization.Hooks.useLocalization

local function formatTags(historyButtonTags) -- 1 equivalent call inferred from this helper
	if typeof(historyButtonTags) == "table" then
		return historyButtonTags
	end
	return { [historyButtonTags] = true }
end

local function setMenuSelection(ref, p, menuSide) -- 1 equivalent call inferred from this helper
	if not ref or not ref.current then
		return
	end
	if menuSide == PopoverSide.Top then
		ref.current.NextSelectionUp = p
	elseif menuSide == PopoverSide.Bottom then
		ref.current.NextSelectionDown = p
	end
end

local function HistoryMenu(props, anchorRef)
	local v
	if props.idleButtonStateIsDown ~= nil then
		v = props.idleButtonStateIsDown
	else
		v = Constants.DEFAULT_CHEVRON_BUTTON_STATE
	end

	local isOpen, setIsOpen = React.useState(false)
	local v2 = isOpen and not v or not isOpen and v
	local localization = useLocalization({ history = "CoreScripts.TopBar.Traversal.History" })

	local ref = React.useRef(nil)

	local ref2 = React.useCallback(function(p)
		setMenuSelection(ref, p, props.menuSide) -- inferred equivalent call
	end, { props.menuSide })

	local tag = React.useMemo(function()
		local formattedTags = if props.historyButtonTags then formatTags(props.historyButtonTags) else {} -- inferred equivalent call
		return Cryo.Dictionary.join(
			{ ["row auto-xy align-y-center align-x-center radius-medium"] = true },
			formattedTags
		)
	end, { props.historyButtonTags })

	local callback = React.useCallback(function()
		if props.onMenuToggled then
			props.onMenuToggled(not isOpen)
		end

		setIsOpen(not isOpen)
	end, { isOpen, props.onMenuToggled })

	local onPressedOutside = React.useCallback(function()
		setIsOpen(false)
		if props.onMenuToggled then
			props.onMenuToggled(false)
		end
	end, {})
	React.useEffect(function()
		if not props.closeMenuConn then
			return
		end

		local connections = props.closeMenuConn(onPressedOutside)
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { props.closeMenuConn, onPressedOutside })

	local onActivated = React.useCallback(function(destination_universe_id: number)
		TraversalTelemetry.sendHistoryMenuItemClick({
			integration_id = "history_dropdown",
			event_type = "click",
			destination_universe_id = tostring(destination_universe_id),
		})

		onPressedOutside()
		if not props.onMenuItemSelected then
			return
		end
		props.onMenuItemSelected(destination_universe_id)
	end, { onPressedOutside, props.onMenuItemSelected })

	local onActivated2 = React.useCallback(function()
		TraversalTelemetry.sendHistoryMenuHistoryClick({
			integration_id = "history_landing",
			event_type = "click",
		})

		onPressedOutside()
		props.onHistorySelected()
	end, { onPressedOutside, props.onHistorySelected })

	local joined = React.useMemo(function()
		local mapped = Cryo.List.map(props.historyItems, function(historyItem)
			return {
				id = historyItem.universeId,
				text = historyItem.text,
				icon = historyItem.icon,
			}
		end)
		local v = {
			id = "history",
			text = localization.history,
			icon = IconName.ClockSpinReverse,
			onActivated = onActivated2,
		}

		local joined = Cryo.List.join(mapped, { v })
		return joined
	end, { props.historyItems })

	return React.createElement(
		View,
		{ tag = "auto-xy" },
		{
			ChevronButton = React.createElement(View, {
				tag = tag,
				onActivated = function()
					TraversalTelemetry.sendHistoryMenuButtonActionEvent({
						integration_id = "history_chevron",
						event_type = not isOpen and "open" or "close",
					})
					callback()
				end,

				ref = ref,
				testId = "--chevron-button",
			}, {
				Chevron = React.createElement(Icon, {
					name = if v2 then IconName.ChevronLargeDown else IconName.ChevronLargeUp,
				}),
			}),
			Menu = React.createElement(Menu, {
				align = PopoverAlign.Start,
				anchorRef = anchorRef or ref,
				isOpen = isOpen,
				items = joined,
				onActivated = onActivated,
				onPressedOutside = onPressedOutside,
				side = props.menuSide,
				size = props.menuSize,
				width = if anchorRef and anchorRef.current then UDim.new(0, anchorRef.current.AbsoluteSize.X) else nil,
				ref = ref2,
			}),
		}
	)
end

return React.memo(React.forwardRef(HistoryMenu))