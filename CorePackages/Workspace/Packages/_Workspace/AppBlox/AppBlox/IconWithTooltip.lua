local CoreGui = game:GetService("CoreGui")
local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Interactable = UIBlox.Core.Control.Interactable
local withHoverTooltip = UIBlox.App.Dialog.TooltipV2.withHoverTooltip
local ControlState = UIBlox.Core.Control.Enum.ControlState
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useDesignTokens = require(parent.Style).useDesignTokens
local useTokens = require(parent.Foundation).Hooks.useTokens
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent.RobloxAppEnums).UiMode

local GetFFlagTenFootUiSupportSortHeaderTooltip = require(parent.SharedFlags).GetFFlagTenFootUiSupportSortHeaderTooltip
local FFlagSduiComponentsUseFoundationTokens = require(parent.SharedFlags).FFlagSduiComponentsUseFoundationTokens

game:DefineFastInt("TooltipHitboxMinSize", 26)

local defineFastFlag = game:DefineFastFlag("LuaAppGateTooltipPositionTracking", false)

local iconsactionsinfo = Images["icons/actions/info"]
local vector2 = Vector2.new(game:GetFastInt("TooltipHitboxMinSize"), game:GetFastInt("TooltipHitboxMinSize"))

local function IconWithTooltip(data)
	local uiModeInfo = useUiModeInfo()
	local tokens = if FFlagSduiComponentsUseFoundationTokens then useTokens() else useDesignTokens()

	local ref = if defineFastFlag then React.useRef(false) else nil

	local ref2 = if defineFastFlag then React.useRef(nil) else nil

	local color3 = tokens.Color.Content.Emphasis.Color3
	local size_600 = tokens.Size.Size_600
	local circle
	local size_0
	if GetFFlagTenFootUiSupportSortHeaderTooltip() then
		circle = tokens.Radius.Circle
		size_0 = tokens.Size.Size_0
	end
	local cursor = if GetFFlagTenFootUiSupportSortHeaderTooltip() then useCursor(UDim.new(0, circle), size_0) else nil

	local disabled = uiModeInfo.uiMode == UiMode.VR

	if uiModeInfo.uiMode == UiMode.VR and not data.supportVR then
		return nil
	end

	if uiModeInfo.uiMode == UiMode.TenFoot and not data.supportTenFootUi then
		return nil
	end

	local v = {
		bodyText = data.hoverText,
		useLargeDropShadow = true,
	}
	local v2 = {
		preferredOrientation = data.tooltipOrientation,
		guiTarget = CoreGui,
		DisplayOrder = 10,
		delayTime = 0.2,
		triggerPointName = data.triggerPointName,
		disabled = disabled,
	}

	local size = data.size or UDim2.new(0, size_600, 0, size_600)
	return withHoverTooltip(v, v2, function(callback, callback2)
		local v, onStateChanged

		if defineFastFlag then
			v = function(p)
				if ref.current then
					callback(p)
				end
			end
			onStateChanged = function(p, p2)
				ref.current = p2 == ControlState.Hover or p2 == ControlState.Selected

				if ref.current and ref2.current then
					callback(ref2.current)
				end
				callback2(p, p2)
			end
		else
			v = callback
			onStateChanged = callback2
		end

		return React.createElement("Frame", {
			Size = size,
			BackgroundTransparency = 1,
			LayoutOrder = data.layoutOrder,
			AnchorPoint = data.anchorPoint,
			Position = data.position,
			ref = if defineFastFlag then ref2 else nil,
			SelectionImageObject = if GetFFlagTenFootUiSupportSortHeaderTooltip() then cursor else nil,
			[React.Change.AbsolutePosition] = v,
			[React.Change.AbsoluteSize] = v,
		}, {
			TooltipIcon = React.createElement(ImageSetLabel, {
				Size = size,
				BackgroundTransparency = 1,
				Image = data.icon or iconsactionsinfo,
				ImageColor3 = data.color or color3,
				ZIndex = 0,
			}),
			Hitbox = React.createElement(Interactable, {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				onStateChanged = onStateChanged,
				[React.Event.Activated] = data.onActivateTooltip,
				ZIndex = 1,
				Selectable = data.selectable,
			}, {
				UISizeConstraint = React.createElement("UISizeConstraint", { MinSize = vector2 }),
			}),
		})
	end)
end

return IconWithTooltip