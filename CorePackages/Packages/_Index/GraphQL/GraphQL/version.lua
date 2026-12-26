local parent = script.Parent
local Object = require(parent.Parent.LuauPolyfill).Object

local versionInfo = Object.freeze({
	major = 15,
	minor = 5,
	patch = 0,
	preReleaseTag = "",
})

return {
	version = "15.5.0",
	versionInfo = versionInfo,
}