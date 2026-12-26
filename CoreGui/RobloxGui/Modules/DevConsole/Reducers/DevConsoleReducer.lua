local parent = script.Parent
local DevConsoleDisplayOptions = require(parent.DevConsoleDisplayOptions)
local MainView = require(parent.MainView)

local MemoryData = require(parent.MemoryData)
local NetworkData = require(parent.NetworkData)
local ScriptsData = require(parent.ScriptsData)
local DataStoresData = require(parent.DataStoresData)
local ServerStatsData = require(parent.ServerStatsData)
local ServerJobsData = require(parent.ServerJobsData)
local ActionBindingsData = require(parent.ActionBindingsData)
local MicroProfiler = require(parent.MicroProfiler)
local DebugVisualizationsData = require(parent.DebugVisualizationsData)
local ScriptProfiler = require(parent.ScriptProfiler)
local LuauHeap = require(parent.LuauHeap)

return function(options, p)
	local options2 = options or {}
	return {
		DisplayOptions = DevConsoleDisplayOptions(options2.DisplayOptions, p),
		MainView = MainView(options2.MainView, p),

		MemoryData = MemoryData(options2.MemoryData, p),
		NetworkData = NetworkData(options2.NetworkData, p),
		ScriptsData = ScriptsData(options2.ScriptsData, p),
		DataStoresData = DataStoresData(options2.DataStoresData, p),
		ServerStatsData = ServerStatsData(options2.ServerStatsData, p),
		ServerJobsData = ServerJobsData(options2.ServerJobsData, p),
		ActionBindingsData = ActionBindingsData(options2.ActionBindingsData, p),
		MicroProfiler = MicroProfiler(options2.MicroProfiler, p),
		DebugVisualizationsData = DebugVisualizationsData(options2.DebugVisualizationsData, p),
		ScriptProfiler = ScriptProfiler(options2.ScriptProfiler, p),
		LuauHeap = LuauHeap(options2.LuauHeap, p),
	}
end