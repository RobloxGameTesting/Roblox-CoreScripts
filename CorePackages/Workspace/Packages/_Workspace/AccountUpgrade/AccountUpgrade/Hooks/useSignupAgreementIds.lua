local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Promise = require(parent.Promise)
local FetchSignupUserAgreements = require(parent.UserAgreements).FetchSignupUserAgreements
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics
local FIntAccountUpgradeAgreementIdsSubmitWaitMs = require(AccountUpgrade.Flags.FIntAccountUpgradeAgreementIdsSubmitWaitMs)

local v = FIntAccountUpgradeAgreementIdsSubmitWaitMs / 1000

local function toAgreementIds(items)
	if items == nil then
		return nil
	end
	local result = {}
	for _, item in items do
		local id = item.id
		if type(id) == "string" and id ~= "" then
			table.insert(result, id)
		end
	end

	if #result == 0 then
		return nil
	end
	return result
end

local function resolveNil()
	return nil
end

local function useSignupAgreementIds(flag: boolean)
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(RoactAnalytics)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		if not flag then
			return Promise.resolve(nil)
		end
		local current = ref.current
			or Promise.try(FetchSignupUserAgreements, roactService, roactService2)
				:andThen(toAgreementIds)
				:catch(resolveNil)
		if ref.current == nil then
			ref.current = current
			current:andThen(function(p)
				if p == nil then
					ref.current = nil
				end
			end)
		end

		return Promise.new(function(resolve)
			current:andThen(resolve)
			Promise.delay(v):andThen(function()
				resolve(nil)
			end)
		end)
	end, { flag, roactService, roactService2 })

	React.useEffect(function()
		if flag then
			callback()
		end
	end, { flag, callback })

	return callback
end

return useSignupAgreementIds