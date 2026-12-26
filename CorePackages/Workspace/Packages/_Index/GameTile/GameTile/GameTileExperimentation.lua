local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString("LuaAppGameTileMigrationExpLayer", "PlayerApp.HomePage.UX.TileLayer")
local FFlagLuaAppUnifyPlayButtonTileIxp = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTileIxp

local function getIsUserInTreatmentAndSendExposureLog(key: string) -- 2 equivalent calls inferred from this helper
	local layerVariables = ExperimentCacheManager.default:getLayerVariables(defineFastString, true)

	if layerVariables and layerVariables[key] ~= nil then
		ExperimentCacheManager.default:sendCustomExposureLog(defineFastString)
		return layerVariables[key]
	end

	return false
end

local function getIsTileMigrationEnabled()
	return getIsUserInTreatmentAndSendExposureLog("IsTileMigrationEnabled") -- inferred equivalent call
end

local fn = if FFlagLuaAppUnifyPlayButtonTileIxp
	then function()
		return getIsUserInTreatmentAndSendExposureLog("IsPlayButtonMigrationEnabled") -- inferred equivalent call
	end
	else nil

return {
	getIsTileMigrationEnabled = getIsTileMigrationEnabled,
	getIsPlayButtonMigrationEnabled = if FFlagLuaAppUnifyPlayButtonTileIxp then fn else nil,
}