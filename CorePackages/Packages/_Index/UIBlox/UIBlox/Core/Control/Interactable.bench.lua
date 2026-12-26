local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Interactable = require(parent.Interactable)

local JestGlobals = require(parent4.Dev.JestGlobals)
local describe = JestGlobals.describe

local benchmarks = require(parent3.Utility.benchmarks)
local mountComponentTimes = benchmarks.mountComponentTimes
local scrollComponentTimes = benchmarks.scrollComponentTimes

local element = Roact.createElement(Interactable, {
	onStateChanged = function() end,
})

describe("Interactable", function()
	mountComponentTimes(element, 100, "Interactable")
	scrollComponentTimes(element, 100, "Interactable")
end)