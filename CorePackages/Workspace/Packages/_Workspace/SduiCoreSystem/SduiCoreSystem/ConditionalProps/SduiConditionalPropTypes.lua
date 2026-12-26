local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local t = require(parent.t)

local FFlagSduiConditionalPropsAppPolicyCondition = require(parent.SharedFlags).FFlagSduiConditionalPropsAppPolicyCondition

local sduiConditionKey = {
	appPolicy = "appPolicy",
	friendInGame = "friendInGame",
	imageQualityLevel = "imageQualityLevel",
	isPortrait = "isPortrait",
	lastInput = "lastInput",
	maxScreenWidth = "maxScreenWidth",
	minScreenWidth = "minScreenWidth",
	performanceLevel = "performanceLevel",
	preferredInput = "preferredInput",
	isSpatial = "isSpatial",
}

local sduiResponsiveKey = {
	imageQualityLevel = "imageQualityLevel",
	isPortrait = "isPortrait",
	lastInput = "lastInput",
	maxScreenWidth = "maxScreenWidth",
	minScreenWidth = "minScreenWidth",
	performanceLevel = "performanceLevel",
	preferredInput = "preferredInput",
	isSpatial = "isSpatial",
}

local union = t.union(t.literal("Touch"), t.literal("Pointer"), t.literal("Directional"))
local interface = t.interface({
	appPolicy = if FFlagSduiConditionalPropsAppPolicyCondition then t.optional(t.array(t.string)) else nil,
	imageQualityLevel = t.optional(t.string),
	isPortrait = t.optional(t.boolean),
	isSpatial = t.optional(t.boolean),
	lastInput = t.optional(union),
	maxScreenWidth = t.optional(t.number),
	minScreenWidth = t.optional(t.number),
	performanceLevel = t.optional(t.string),
	preferredInput = t.optional(union),
})
return {
	SduiConditionKey = sduiConditionKey,
	SduiResponsiveKey = sduiResponsiveKey,
	ConditionalPropsInterface = {
		propOverrides = t.table,
		conditions = t.optional(interface),
	},
}