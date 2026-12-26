local CorePackages = game:GetService("CorePackages")
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch

local Package = script.Parent.Parent

local GetExperienceSourceLanguage = require(Package.Network.GetExperienceSourceLanguage)

local SetSourceLanguageName = require(Package.Actions.SetSourceLanguageName)

return function()
	return PerformFetch.Single("GetExperienceSourceLanguage", function(object)
		return GetExperienceSourceLanguage():andThen(function(p)
			object:dispatch(SetSourceLanguageName(p))
		end)
	end)
end