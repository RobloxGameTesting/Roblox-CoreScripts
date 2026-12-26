local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Cryo = require(CorePackages.Packages.Cryo)
local Package = script.Parent.Parent
local SetCollectibleResellableInstances = require(Package.Actions.SetCollectibleResellableInstances)
local CollectibleInstance = require(Package.Models.CollectibleInstance)

return Rodux.createReducer({}, {
	[SetCollectibleResellableInstances.name] = function(p, p2)
		local collectibleItemId = p2.collectibleItemId

		local collectibleInstancesByCollectibleInstanceId = {}
		for _, collectibleItemInstance in p2.collectibleItemInstances do
			local collectibleInstance = CollectibleInstance.fromGetCollectibleItemInstances(collectibleItemInstance)
			collectibleInstancesByCollectibleInstanceId[collectibleInstance.collectibleInstanceId] = collectibleInstance
		end

		return Cryo.Dictionary.join(p, { [collectibleItemId] = collectibleInstancesByCollectibleInstanceId })
	end,
})