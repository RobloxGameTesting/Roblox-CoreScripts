local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local Signals = require(parent.Signals)

local function isBinding(callback) -- 2 equivalent calls inferred from this helper
	return ReactIs.isBinding(callback)
end

local function isSignal(callback): boolean -- 2 equivalent calls inferred from this helper
	return type(callback) == "function"
end

local function peek(callback)
	if isBinding(callback) then -- inferred equivalent call
		return callback:getValue()
	elseif isSignal(callback) then -- inferred equivalent call
		return callback(false)
	end
	return callback
end

local function kindOf(callback): string?
	if isBinding(callback) then -- inferred equivalent call
		return "binding"
	elseif isSignal(callback) then -- inferred equivalent call
		return "signal"
	end
	return nil
end

local function combine(kind: string, items, callback)
	if kind == "binding" then
		return React.joinBindings(items):map(callback)
	end
	return Signals.createComputed(function(p)
		local dict = {}
		for k, item in items do
			dict[k] = item(p)
		end
		return callback(dict)
	end)
end

return {
	isBinding = isBinding,
	isSignal = isSignal,
	peek = peek,
	kindOf = kindOf,
	combine = combine,
}