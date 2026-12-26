local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch
local Package = script.Parent.Parent
local Thunk = require(Package.Thunk)
local AssetInfo = require(Package.Models.AssetInfo)
local BundleInfo = require(Package.Models.BundleInfo)
local Network = require(Package.Services.Network)
local SetAssets = require(Package.Actions.SetAssets)
local SetBundles = require(Package.Actions.SetBundles)
local GetExperiencePlayability = require(Package.Thunks.GetExperiencePlayability)
local GetExperienceInfo = require(Package.Thunks.GetExperienceInfo)
local createInspectAndBuyKeyMapper = require(Package.createInspectAndBuyKeyMapper)
local SendCounter = require(Package.Thunks.SendCounter)
local Constants = require(Package.Constants)

local list = { Network }

local inspectAndBuyKeyMapper = createInspectAndBuyKeyMapper("getItemDetails")

local function GetItemDetails(p, avatarItemType)
	return Thunk.new(script.Name, list, function(object, networks)
		local network = networks[Network]

		local result = inspectAndBuyKeyMapper(object:getState().storeId, p, avatarItemType)

		return PerformFetch.Single(result, function()
			return network.getItemDetails(p, avatarItemType):andThen(function(p)
				if avatarItemType == Enum.AvatarItemType.Asset then
					local assetInfo = AssetInfo.fromGetItemDetails(p)
					object:dispatch(SetAssets({ assetInfo }))
				elseif avatarItemType == Enum.AvatarItemType.Bundle then
					local bundleInfo = BundleInfo.fromGetItemDetails(p)
					object:dispatch(SetBundles({ bundleInfo }))
				else
					object:dispatch(SendCounter(Constants.Counters.GetItemDetailsRespondedWithUnknownItemType))
				end

				if p.CreatingUniverseId then
					object:dispatch(GetExperiencePlayability(p.CreatingUniverseId))
					object:dispatch(GetExperienceInfo(p.CreatingUniverseId))
				end

				object:dispatch(
					SendCounter(Constants.Counters.GetItemDetails .. Constants.CounterSuffix.RequestSucceeded)
				)
			end, function(_)
				object:dispatch(
					SendCounter(Constants.Counters.GetItemDetails .. Constants.CounterSuffix.RequestRejected)
				)
			end)
		end)(object):catch(function(_)
			object:dispatch(SendCounter(Constants.Counters.GetItemDetails .. Constants.CounterSuffix.RequestFailed))
		end)
	end)
end

return GetItemDetails