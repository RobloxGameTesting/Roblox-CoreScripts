local PlayabilityRodux = script:FindFirstAncestor("PlayabilityRodux")
local parent = PlayabilityRodux.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum
local FFlagLuaAppPlayableUxTreatment = require(parent.SharedFlags).FFlagLuaAppPlayableUxTreatment
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT

local Result = require(parent.Result)

local PlayabilityStatusModel = {}

function PlayabilityStatusModel.new()
	return {}
end

function PlayabilityStatusModel.mock()
	local playabilityStatusModel = PlayabilityStatusModel.new()
	playabilityStatusModel.universeId = "149757"
	playabilityStatusModel.isPlayable = true
	playabilityStatusModel.playabilityStatus = PlayabilityStatusEnum.Playable

	return playabilityStatusModel
end

function PlayabilityStatusModel.fromJsonData(data)
	if type(data.universeId) ~= "number" and type(data.universeId) ~= "string" then
		return Result.error("PlayabilityStatus.fromJsonData expects universeId to be a number or a string")
	end
	if type(data.isPlayable) ~= "boolean" then
		return Result.error("PlayabilityStatus.fromJsonData expects isPlayable to be a boolean")
	end
	if type(data.playabilityStatus) ~= "string" then
		return Result.error("PlayabilityStatus.fromJsonData expects playabilityStatus to be a string")
	end

	local playabilityStatusModel = PlayabilityStatusModel.new()
	playabilityStatusModel.universeId = tostring(data.universeId)
	playabilityStatusModel.isPlayable = data.isPlayable
	playabilityStatusModel.playabilityStatus = data.playabilityStatus
	playabilityStatusModel.unplayableDisplayText = data.unplayableDisplayText

	if type(data.demoModeAvailable) == "boolean" then
		playabilityStatusModel.demoModeAvailable = data.demoModeAvailable
	end

	if FFlagLuaAppPlayButtonPrivatePT then
		local privatePlaytestInfo = data.privatePlaytestInfo
		if type(privatePlaytestInfo) == "table" and type(privatePlaytestInfo.isPlayable) == "boolean" then
			playabilityStatusModel.privatePlaytestInfo = {
				isPlayable = privatePlaytestInfo.isPlayable,
				playabilityStatus = privatePlaytestInfo.playabilityStatus,
			}
		end
	end

	if FFlagLuaAppPlayableUxTreatment then
		local playableUxTreatment = data.playableUxTreatment
		if
			playableUxTreatment
			and type(playableUxTreatment) == "table"
			and type(playableUxTreatment.treatment) == "string"
		then
			playabilityStatusModel.playableUxTreatment = {
				treatment = playableUxTreatment.treatment,
				data = playableUxTreatment.data,
			}
		end
	end

	return Result.success(playabilityStatusModel)
end

return PlayabilityStatusModel