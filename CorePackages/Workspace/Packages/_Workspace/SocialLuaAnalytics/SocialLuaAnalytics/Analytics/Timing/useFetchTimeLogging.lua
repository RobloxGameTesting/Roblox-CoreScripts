local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local React = require(parent.React)

local useLoadingTimers = require(script.Parent.useLoadingTimers)

local function useFetchTimeLogging(data)
	local loadingTimers = useLoadingTimers({})
	local ref = React.useRef("")

	local loading = data.loading
	local err = data.error

	React.useEffect(function()
		if loading then
			ref.current = loadingTimers.start(data.timerKey)
		end

		if not loading and ref.current == data.timerKey then
			local result = loadingTimers.stop(data.timerKey)
			ref.current = ""
			if err then
				data.onError(result, data.timerKey)
			else
				data.onSuccess(result, data.timerKey)
			end
		end
	end, { data.timerKey, loading, err })
end

return useFetchTimeLogging