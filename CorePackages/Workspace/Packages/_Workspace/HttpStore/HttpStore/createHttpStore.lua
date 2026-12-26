local parent = script.Parent
local parent2 = parent.Parent
local InternalHttpStore = require(parent2.InternalHttpStore)
local Signals = require(parent2.Signals)

local createErrorStatusHandler = require(parent.Handlers.createErrorStatusHandler)
local GetHttpStore = InternalHttpStore.GetHttpStore

local Types = require(parent.Types)
local HttpSessionTracker = require(parent.HttpSessionTracker)

local function createHttpStore(name, p)
	local httpStore = GetHttpStore(p)
	local dict = {}

	return {
		fetch = function(key: string, p)
			local currentSession = HttpSessionTracker.currentSession()
			if dict[currentSession] == nil then
				dict[currentSession] = {}
			end

			local fetched, cancelRequest = httpStore.fetch(key, p)

			fetched = createErrorStatusHandler(name)(fetched)

			dict[currentSession][key] = {
				getFetchSignal = fetched,
				cancelRequest = cancelRequest,
			}
			return fetched, cancelRequest
		end,
		cancelAll = function()
			local currentSession = HttpSessionTracker.currentSession()
			if dict[currentSession] then
				for _, v in dict[currentSession] do
					v.cancelRequest()
				end
			end
			dict[currentSession] = nil
			HttpSessionTracker.cancelAll()
			local currentSession2 = HttpSessionTracker.currentSession()
			dict[currentSession2] = {}
		end,
	}
end

return createHttpStore