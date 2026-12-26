local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Logger = require(Foundation.Utility.Logger)

local Interactable = require(Foundation.Components.Interactable)

local Flags = require(Foundation.Utility.Flags)
local GuiObjectChildren = require(Foundation.Utility.GuiObjectChildren)
local Types = require(Foundation.Components.Types)
local useDefaultTags = require(Foundation.Utility.useDefaultTags)
local withDefaults = require(Foundation.Utility.withDefaults)
local withGuiObjectProps = require(Foundation.Utility.withGuiObjectProps)

local useStyleTags = require(Foundation.Providers.Style.useStyleTags)

local ControlState = require(Foundation.Enums.ControlState)

local options = {
	layout = { SortOrder = Enum.SortOrder.LayoutOrder },
	AutoLocalize = false,
	BorderSizePixel = 0,
	isDisabled = false,
}

local flag = false

local function View(p, ref)
	local result = withDefaults(p, options)

	local text = result.backgroundStyle ~= nil and "gui-object-defaults x-default-transparency" or "gui-object-defaults"

	local defaultTags = useDefaultTags(result.tag, text)
	local styleTags = useStyleTags(defaultTags)

	local hasOnStateChanged = result.onStateChanged ~= nil
		or result.onActivated ~= nil
		or result.onSecondaryActivated ~= nil

	local v = if Flags.FoundationViewMemoizationChanges
		then result.GroupTransparency ~= nil and (type(result.GroupTransparency) == "table" or result.GroupTransparency > 0)
		else React.useMemo(function(): boolean
			if result.GroupTransparency ~= nil then
				if type(result.GroupTransparency) == "table" then
					return true
				end
				return result.GroupTransparency > 0
			end

			return false
		end, { result.GroupTransparency })

	local component

	if Flags.FoundationViewMemoizationChanges then
		component = v and "CanvasGroup" or hasOnStateChanged and "ImageButton" or "Frame"

		if v and hasOnStateChanged and not result.isDisabled and not flag then
			flag = true
			Logger:warning("Some state changes are not supported with GroupTransparency")
		end
	else
		component = React.useMemo(function(): string
			if v then
				if hasOnStateChanged and not result.isDisabled then
					Logger:warning("Some state changes are not supported with GroupTransparency")
				end
				return "CanvasGroup"
			elseif hasOnStateChanged then
				return "ImageButton"
			end
			return "Frame"
		end, { v, hasOnStateChanged })
	end

	local props = withGuiObjectProps(result, {
		AutoButtonColor = if component == "ImageButton" then false else nil,
		GroupTransparency = if v then result.GroupTransparency else nil,

		ref = ref,
		[React.Tag] = styleTags,
	})
	local currentComponent = component

	if hasOnStateChanged then
		currentComponent = Interactable
		props.component = component
		props.onActivated = result.onActivated
		props.onSecondaryActivated = result.onSecondaryActivated
		props.onStateChanged = result.onStateChanged
		props.stateLayer = result.stateLayer
		props.isDisabled = result.isDisabled
		props.cursor = result.cursor
	end

	return React.createElement(currentComponent, props, GuiObjectChildren(result))
end

return React.memo(React.forwardRef(View))