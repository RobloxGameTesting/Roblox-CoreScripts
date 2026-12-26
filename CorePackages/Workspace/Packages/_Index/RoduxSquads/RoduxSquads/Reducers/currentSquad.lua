local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent
local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)
local CurrentSquadUpdated = require(RoduxSquads.Actions).CurrentSquadUpdated
local SelfPermissionUpdated = require(RoduxSquads.Actions).SelfPermissionUpdated
local SquadModel = require(RoduxSquads.Models).SquadModel
local PersistStorage = require(RoduxSquads.Persists.PersistStorage)
local createPersistReducer = require(RoduxSquads.Persists.PersistReducer).createPersistReducer

local RoduxSquadsTypes = require(script.Parent.Parent.RoduxSquadsTypes)

local FFlagEnableSquadRegroupExperimentation = require(parent.SharedFlags).FFlagEnableSquadRegroupExperimentation

return function(p)
	local networkingSquads = p.NetworkingSquads
	local function fn(data, data2)
		if data == nil or data.squadId ~= data2.squadId then
			if data2.deletedAtTime and data2.deletedAtTime ~= "" then
				return data
			elseif not data or data.parentChannelId ~= data2.parentChannelId then
				return data2
			end

			if data.createdAtTime < data2.createdAtTime then
				return data2
			end
		else
			if data2.deletedAtTime and data2.deletedAtTime ~= "" then
				return nil
			elseif data.updatedAtTime < data2.updatedAtTime then
				return data2
			elseif data.updatedAtTime == data2.updatedAtTime then
				if data.parentChannelId ~= data2.parentChannelId then
					return data2
				end

				local sorted = Cryo.List.sort(Cryo.List.map(data.members, function(member)
					return member.userId
				end))
				local sorted2 = Cryo.List.sort(Cryo.List.map(data2.members, function(member)
					return member.userId
				end))

				local sorted3 = Cryo.List.sort(Cryo.List.map(data.invitees, function(invitee)
					return tostring(invitee.userId) .. tostring(invitee.invitedAtTimestampMs)
				end))

				local sorted4 = Cryo.List.sort(Cryo.List.map(data2.invitees, function(invitee)
					return tostring(invitee.userId) .. tostring(invitee.invitedAtTimestampMs)
				end))

				if not Cryo.List.equals(sorted, sorted2) or not Cryo.List.equals(sorted3, sorted4) then
					return data2
				end

				if FFlagEnableSquadRegroupExperimentation then
					local selfPermissions = data.selfPermissions
					local selfPermissions2 = data2.selfPermissions
					if (selfPermissions == nil) ~= (selfPermissions2 == nil) then
						return data2
					elseif
						selfPermissions
						and selfPermissions2
						and not Cryo.Dictionary.equals(selfPermissions, selfPermissions2)
					then
						return data2
					end
				end
			end
		end

		return data
	end

	return createPersistReducer(
		Cryo.Dictionary.join({
			storage = PersistStorage.new("currentSquadStore"),
		}, p.currentSquad or {}),
		Rodux.createReducer(nil, {
			[networkingSquads.CreateOrJoinSquad.Succeeded.name] = function(data, p)
				local groupUp = p.responseBody.groupUp
				return fn(data, SquadModel.format(groupUp))
			end,

			[networkingSquads.GetSquadActive.Succeeded.name] = function(data, p)
				local groupUp = p.responseBody.groupUp

				if groupUp then
					return fn(data, SquadModel.format(groupUp))
				end
				return nil
			end,

			[networkingSquads.GetSquadFromSquadId.Succeeded.name] = function(data, p)
				local groupUp = p.responseBody.groupUp
				local squadId = data and data.squadId
				if groupUp and groupUp.groupUpId == squadId then
					return fn(data, SquadModel.format(groupUp))
				end
				return data
			end,

			[networkingSquads.JoinSquad.Succeeded.name] = function(data, p)
				local groupUp = p.responseBody.groupUp
				return fn(data, SquadModel.format(groupUp))
			end,

			[networkingSquads.LeaveSquad.Succeeded.name] = function(p, p2)
				local groupUpId = p2.postBody.groupUpId
				return if p and p.squadId == groupUpId then nil else p
			end,

			[networkingSquads.ActOnPartyNudge.Succeeded.name] = function(data, p)
				local groupUp = p.responseBody.groupUp
				if groupUp then
					return fn(data, SquadModel.format(groupUp))
				end
				return data
			end,

			[CurrentSquadUpdated.name] = function(data, p)
				local squad = p.payload.squad
				if not squad then
					return nil
				end

				return fn(data, SquadModel.format(squad))
			end,

			[SelfPermissionUpdated.name] = function(p, p2)
				if not FFlagEnableSquadRegroupExperimentation then
					return p
				end

				if p == nil then
					return p
				end

				local selfPermissions = p2.payload and p2.payload.selfPermissions
				if selfPermissions == nil then
					return p
				end
				local selfPermissions2 = p.selfPermissions or {}
				local joined = Cryo.Dictionary.join(selfPermissions2, selfPermissions)
				local joined2 = Cryo.Dictionary.join(p, { selfPermissions = joined })
				return joined2
			end,
		})
	)
end