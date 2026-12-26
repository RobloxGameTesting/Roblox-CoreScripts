-- 7 of 8 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object
local NavigationSymbol = require(parent.NavigationSymbol)

local POP_TOKEN = NavigationSymbol("POP")
local POP_TO_TOP_TOKEN = NavigationSymbol("POP_TO_TOP")
local PUSH_TOKEN = NavigationSymbol("PUSH")
local RESET_TOKEN = NavigationSymbol("RESET")
local REPLACE_TOKEN = NavigationSymbol("REPLACE")
local COMPLETE_TRANSITION_TOKEN = NavigationSymbol("COMPLETE_TRANSITION")

local StackActions = {
	Pop = POP_TOKEN,
	PopToTop = POP_TO_TOP_TOKEN,
	Push = PUSH_TOKEN,
	Reset = RESET_TOKEN,
	Replace = REPLACE_TOKEN,
	CompleteTransition = COMPLETE_TRANSITION_TOKEN,
}

setmetatable(StackActions, {
	__index = function(_self, key)
		error(("%q is not a valid member of StackActions"):format(tostring(key)), 2)
	end,
})

function StackActions.pop(payload)
	local _ref = { type = POP_TOKEN }
	return if payload then Object.assign(_ref, payload) else _ref
end

function StackActions.popToTop(payload)
	local _ref = { type = POP_TO_TOP_TOKEN }
	return if payload then Object.assign(_ref, payload) else _ref
end

function StackActions.push(payload)
	local _ref = { type = PUSH_TOKEN }
	return if payload then Object.assign(_ref, payload) else _ref
end

function StackActions.reset(payload)
	local _ref = { type = RESET_TOKEN }
	return if payload then Object.assign(_ref, payload) else _ref
end

function StackActions.replace(payload)
	local _ref = { type = REPLACE_TOKEN, preserveFocus = true }
	return if payload then Object.assign(_ref, payload) else _ref
end

function StackActions.completeTransition(payload)
	local _ref = { type = COMPLETE_TRANSITION_TOKEN, preserveFocus = true }
	return if payload then Object.assign(_ref, payload) else _ref
end

return StackActions