local CorePackages = game:GetService("CorePackages")
local CollectibleInstance = require(script.Parent.Parent.Models.CollectibleInstance)
local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(collectibleItemId: string?, collectibleItemInstances)
	return {
		collectibleItemId = collectibleItemId,
		collectibleItemInstances = collectibleItemInstances,
	}
end)