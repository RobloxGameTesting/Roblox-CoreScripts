local fFlagEnablePLTPrefetchCallbacks = game:DefineFastFlag("EnablePLTPrefetchCallbacks", false)

local resolveEnumItem = require(script.Parent.resolveEnumItem)
local signalWith = require(script.Parent.signalWith)

local PageGate = {}

PageGate.FFlagEnablePLTPrefetchCallbacks = fFlagEnablePLTPrefetchCallbacks

PageGate.Page = {
	AvatarEditor = "AvatarEditor",
	Party = "Party",
	ExperienceDetail = "ExperienceDetail",
	AvatarMarketplace = "AvatarMarketplace",
}

PageGate.Milestone = {
	Interactive = "Interactive",
	SurfaceMounted = "SurfaceMounted",
	FunctionallyReady = "FunctionallyReady",
	SurfaceReady = "SurfaceReady",
}

local v = {
	isEnabled = function()
		return game:GetEngineFeature("PageMilestoneSignalEnabled")
	end,
	getService = function()
		return game:GetService("AppLifecycleObserverService")
	end,
	resolveEnumItem = resolveEnumItem,
	defer = function(callback)
		task.defer(callback)
	end,
	warn = warn,
}

function PageGate.signal(a: string, b: string)
	signalWith(v, a, b)
end

return PageGate