local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local DataHydration = require(parent.DataHydration)
local DataStatus = DataHydration.DataStatus

local UserList = require(parent.UserList)
local ButtonTypes = UserList.Enums.ButtonTypes

local mapProfileCTAToRowCTA = require(SocialTabsPage.Utils.mapProfileCTAToRowCTA)
local Types = require(SocialTabsPage.Common.Types)

local function fn()
	return nil
end

local function useCTAForRow(p, p2, p3: string, data)
	local v = if p then p.data else fn
	local v2 = if p then p.status else fn

	local signalState = useSignalState(v)
	local signalState2 = useSignalState(v2)

	return React.useMemo(function()
		if signalState2 == DataStatus.NotReady then
			return nil
		end

		local result = mapProfileCTAToRowCTA(signalState, p2, p3)

		if result and result.type == ButtonTypes.Join and data then
			local onActivated = result.onActivated
			return {
				type = result.type,
				onActivated = function()
					if onActivated then
						onActivated()
					end
					data.joinExperience()
				end,
				isDisabled = not data.isInExperience,
				isLoading = data.isLoading,
			}
		end

		return result
	end, { signalState, signalState2, p2, p3, data })
end

return useCTAForRow