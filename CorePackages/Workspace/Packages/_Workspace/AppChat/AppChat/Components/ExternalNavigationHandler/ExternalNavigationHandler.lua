local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local usePrevious = RoactUtils.Hooks.usePrevious

function ExternalNavigationHandler(data)
	local function fn() -- 1 equivalent call inferred from this helper
		return data.requestId ~= data.completedRequestId and data.screen
	end

	local ref = useRef({})

	local function fn2()
		local screen = data.screen
		local fn3 = data.navigationByScreen[screen]

		if fn3 then
			fn3(data.params)
		else
			assert(ref.current, "Queue for ExternalNavigationHandler can't be nil")
			local list = ref.current[screen] or {}
			table.insert(list, data.params)
			ref.current[screen] = list
		end

		data.completeExternalNavigation(data.requestId)
	end

	useEffect(function()
		if fn() then -- inferred equivalent call
			fn2()
		end
	end, { data.requestId, data.completedRequestId, data.screen })

	local previous = usePrevious(data.navigationByScreen)
	useEffect(function()
		assert(ref.current, "Queue for ExternalNavigationHandler can't be nil")
		if previous == nil then
			return
		end

		for k, list in pairs(ref.current) do
			assert(previous, "")
			local entry = previous[k]
			local fn3 = data.navigationByScreen[k]
			if entry == fn3 or not fn3 then
				continue
			end

			for _, item in ipairs(list) do
				fn3(item)
			end
			ref.current[k] = nil
		end
	end, { data.navigationByScreen })

	return nil
end

return memo(ExternalNavigationHandler)