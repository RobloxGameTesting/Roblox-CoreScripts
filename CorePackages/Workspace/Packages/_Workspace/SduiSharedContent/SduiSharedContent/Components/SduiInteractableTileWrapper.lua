local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local AppBlox = require(parent.AppBlox)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local SduiTileOverflowMenu = require(SduiSharedContent.Components.SduiTileOverflowMenu)

local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local useSignalState = SignalsReact.useSignalState
local useUidRefString = SduiCoreSystem.useUidRefString

local function InteractableTileWrapperMenu(props)
	local isHovered = useSignalState(props.getIsHovered)
	local isSelected = useSignalState(props.getIsSelected)

	return React.createElement(SduiTileOverflowMenu, {
		componentConfig = props.componentConfig,
		debugName = "SduiInteractableTileWrapper.OverflowMenu",
		isHovered = isHovered,
		isSelected = isSelected,
		menuKey = props.menuKey,
		parentRef = props.parentRef,
		sduiContext = props.sduiContext,
		zIndex = 5,
	})
end

local function useTileMenu(sduiContext)
	local uidRefString = useUidRefString()
	local menuKey = `sdui-interactable-tile-wrapper-{uidRefString.current}`
	local ref = React.useRef(nil)

	local result = React.useMemo(function()
		local signal, setIsHovered = Signals.createSignal(false)
		local signal2, setIsSelected = Signals.createSignal(false)
		return {
			getIsHovered = signal,
			setIsHovered = setIsHovered,
			getIsSelected = signal2,
			setIsSelected = setIsSelected,
		}
	end, {})

	local triggerFeedback = sduiContext.dependencies.triggerFeedback
	local appPage = sduiContext.appPage

	return React.useMemo(function()
		return {
			menuKey = menuKey,
			tileRef = ref,
			getIsHovered = result.getIsHovered,
			getIsSelected = result.getIsSelected,
			tileHandlers = {
				setGuiObject = function(current)
					ref.current = current
				end,

				onMouseEnter = function()
					result.setIsHovered(true)
				end,
				onMouseLeave = function()
					result.setIsHovered(false)
				end,
				onSelectionGained = function()
					result.setIsSelected(true)
				end,
				onSelectionLost = function()
					result.setIsSelected(false)
				end,
				onTouchLongPress = function()
					local overflowMenuSignalStore = getOverflowMenuSignalStore()
					if triggerFeedback and not overflowMenuSignalStore.getIsMenuOpen(menuKey) then
						triggerFeedback("TileLongPress", "Press", appPage or "Unknown")
					end
					overflowMenuSignalStore.openMenu(menuKey)
				end,
			},
		}
	end, { menuKey, result, triggerFeedback, appPage })
end

local function SduiInteractableTileWrapper(data)
	local tileMenu = useTileMenu(data.sduiContext)

	local overflowMenuComponent = data.overflowMenuComponent
	local sduiContext = data.sduiContext
	local thumbnailOverflowMenuComponent = React.useMemo(function()
		if overflowMenuComponent then
			return (React.createElement(InteractableTileWrapperMenu, {
				sduiContext = sduiContext,
				componentConfig = overflowMenuComponent,
				menuKey = tileMenu.menuKey,
				parentRef = tileMenu.tileRef,
				getIsHovered = tileMenu.getIsHovered,
				getIsSelected = tileMenu.getIsSelected,
			}))
		end
		return nil
	end, { overflowMenuComponent, sduiContext, tileMenu })

	local tileComponent = data.tileComponent
	if not tileComponent then
		return nil
	end

	local extraLocalProps = {
		size = data.size,
		layoutOrder = data.layoutOrder,
		selectionOrder = data.selectionOrder,
	}
	if thumbnailOverflowMenuComponent then
		extraLocalProps = Cryo.Dictionary.join(extraLocalProps, tileMenu.tileHandlers, {
			thumbnailOverflowMenuComponent = thumbnailOverflowMenuComponent,
		})
	end

	return React.cloneElement(tileComponent, {
		parentAnalyticsContext = data.analyticsContext,
		extraLocalProps = extraLocalProps,
	})
end

return React.memo(SduiInteractableTileWrapper)