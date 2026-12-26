local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local Promise = require(parent.Promise)
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus

local EventTypes = require(SocialLuaAnalytics.Analytics.Enums).EventTypes

local LuauPolyfill = require(parent.LuauPolyfill)

local Timers = require(script.Parent.Timers)

local function reportPromiseLoadingTimeWrapper(callback, callback2, p)
	local function reportPromiseLoadingTime(...)
		local args = { ... }

		local timers = Timers()
		local result = timers.start()

		local function fn(status: string, result2)
			if p and p.fireEvent then
				local result3 = timers.stop(result)
				local v = callback2(unpack(args)) or {}

				p.fireEvent(EventTypes.LoadingTime, {
					fetch = v.fetch,
					nextPage = v.nextPage,
					status = status,
					result = result2,
				}, result3)
			end
		end

		return callback(...)
			:andThen(function(result)
				pcall(function()
					fn(retrievalStatus.Done, result)
				end)
				return result
			end)
			:catch(function(err)
				pcall(function()
					fn(retrievalStatus.Failed)
				end)
				return Promise.reject(err)
			end)
	end

	return reportPromiseLoadingTime
end

return reportPromiseLoadingTimeWrapper