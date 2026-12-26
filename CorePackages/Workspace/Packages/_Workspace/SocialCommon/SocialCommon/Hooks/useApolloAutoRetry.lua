local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local StatusCodesToRetry = require(script.Parent.StatusCodesToRetry)

local function shouldRetryRequest(object) -- 2 equivalent calls inferred from this helper
	if object.error then
		local deepValue = config.Dictionary.getDeepValue(object, "error.graphQLErrors")
		if deepValue and deepValue[1] then
			local deepValue2 = config.Dictionary.getDeepValue(deepValue[1], "extensions.status")
			return StatusCodesToRetry[deepValue2] or false
		end
	end

	return false
end

local function useApolloAutoRetry(object, p)
	local retryCount, setRetryCount = React.useState(0)
	local state, setState = React.useState(false)

	React.useEffect(function()
		if shouldRetryRequest(object) and retryCount < p.retryCount and not state then -- inferred equivalent call
			setState(true)

			task.delay(2 ^ retryCount + math.random(), function()
				object:refetch()
				setState(false)
				setRetryCount(retryCount + 1)
			end)
		end
	end, { object, state, retryCount })

	local result = React.useMemo(function()
		return Cryo.Dictionary.join(object, {
			isRetrying = shouldRetryRequest(object) and retryCount < p.retryCount, -- inferred equivalent call
			retryCount = retryCount,
		})
	end, { object, retryCount })

	return result
end

return useApolloAutoRetry