local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior

local FFlagPurchasePromptVLOPUpsellSettingsEntryPoint = require(Package.Flags.FFlagPurchasePromptVLOPUpsellSettingsEntryPoint)

local FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint = require(Package.Flags.FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint)

local function mergeRefs(callback, callback2) -- 2 equivalent calls inferred from this helper
	return function(current)
		if type(callback) == "function" then
			callback(current)
		elseif callback ~= nil then
			callback.current = current
		end

		if type(callback2) == "function" then
			callback2(current)
		elseif callback2 ~= nil then
			callback2.current = current
		end
	end
end

local function useFocusNavigationRefs(p, callback, flag: boolean?)
	local defaultFocusBehavior, callback2 = useDefaultFocusBehavior()
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = { handler = InputHandlers.onRelease(p) },
		},
		isAutoFocusRoot = true,
		isFocusable = if FFlagPurchasePromptVLOPUpsellSettingsEntryPoint or FFlagPurchasePromptVLOPAppUpsellSettingsEntryPoint
			then flag
			else nil,
	})

	local mergedRefs = React.useMemo(function()
		return mergeRefs(focusRoot, callback2) -- inferred equivalent call
	end, { focusRoot, callback2 })

	local ref = React.useRef(nil)
	local mergedRefs2 = React.useMemo(function()
		return mergeRefs(ref, defaultFocusBehavior) -- inferred equivalent call
	end, { defaultFocusBehavior })

	local ref2 = React.useRef(false)
	React.useEffect(function()
		local current = ref.current
		if current and not ref2.current then
			ref2.current = true
			if callback then
				callback(current)
			end
		end
	end, { ref.current, callback })

	return mergedRefs, mergedRefs2
end

return useFocusNavigationRefs