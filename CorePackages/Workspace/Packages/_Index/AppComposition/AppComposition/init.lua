local parent = script.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane

local CompositionTags = require(script.CompositionTags)
local useCompositionLayout = require(script.useCompositionLayout)

local CompositionConfig = if FFlagEnableSplitPane then require(script.CompositionConfig) else nil
local resolveBreakpoint = if FFlagEnableSplitPane then require(script.resolveBreakpoint) else nil

local setupCompositionStyleRules = require(script.setupCompositionStyleRules)
local CompositionStyleSheet = require(script.CompositionStyleSheet)

local AppCompositionTypes = require(script.AppCompositionTypes)
local AppCompositionEnums = require(script.AppCompositionEnums)

return {
	CompositionTags = CompositionTags,
	useCompositionLayout = useCompositionLayout,
	resolveBreakpoint = resolveBreakpoint,
	getRegionOverrides = if FFlagEnableSplitPane then CompositionConfig.getRegionOverrides else nil,
	RegionName = if FFlagEnableSplitPane then AppCompositionEnums.RegionName else nil,

	CompositionStyleSheet = CompositionStyleSheet,
	setupCompositionStyleRules = setupCompositionStyleRules,
	["jest.config"] = script["jest.config"],
}