local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local function useLatestUsername(callback, callback2, current)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	local ref3 = React.useRef(current)
	ref3.current = current

	React.useEffect(function()
		if callback2 == nil then
			return nil
		end
		local function onLatestIdChanged(p)
			local result = callback(p)
			local current = result ~= nil and result == callback2(p)
			local refCurrent = ref2.current
			ref2.current = current

			local current2 = ref3.current
			if current2 == nil then
				return
			end
			if current and not refCurrent then
				current2(ref.current)
			end
		end
		local effect = Signals.createEffect(onLatestIdChanged)
		return function()
			effect()
			if ref2.current then
				ref2.current = false
				local current = ref3.current
				if current ~= nil then
					current(nil)
				end
			end
		end
	end, { callback, callback2 })

	local ref4 = React.useRef(current)
	React.useEffect(function()
		local refCurrent = ref4.current
		ref4.current = current
		if refCurrent == current or not ref2.current then
			return
		end
		if refCurrent ~= nil then
			refCurrent(nil)
		end
		if current ~= nil then
			current(ref.current)
		end
	end, { current })

	local callback3 = React.useCallback(function(current)
		ref.current = current
		local refCurrent = ref3.current
		if ref2.current and refCurrent ~= nil then
			refCurrent(current)
		end
	end, {})

	return callback3
end

return useLatestUsername