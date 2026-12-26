local duration = game:DefineFastInt("CorescriptMemoryPeriodSeconds", 30)
local FFlagEnableCorescriptMemoryTracker = require(script.Parent.Parent.Flags.FFlagEnableCorescriptMemoryTracker)
local defineFastFlag = game:DefineFastFlag("EnableMemorySnapshotCategories", false)

local Stats = game:GetService("Stats")
local TelemetryService = game:GetService("TelemetryService")
local Memory = script:FindFirstAncestor("Memory")
local parent = Memory.Parent
local DeviceTier = require(parent.Devices).DeviceTier

local MemoryScope = require(script.Parent.MemoryScope)

local function GetMemoryPerformanceStatsItem(): Instance? -- 2 equivalent calls inferred from this helper
	local performanceStats = Stats and Stats:FindFirstChild("PerformanceStats")
	if not performanceStats then
		return nil
	end
	local memory = performanceStats:FindFirstChild("Memory")
	return memory
end

local function GetChildValue(memoryPerformanceStatsItem, text: string?): string -- 1 equivalent call inferred from this helper
	if text == nil then
		return tostring(memoryPerformanceStatsItem:GetValue())
	end
	local instance = memoryPerformanceStatsItem
	for _, childName in ipairs(string.split(text, "#")) do
		local statsItem = instance:FindFirstChild(childName)
		if not statsItem or not statsItem:IsA("StatsItem") then
			return "-1"
		end
		instance = statsItem
	end
	return tostring(instance:GetValue())
end

local function GetLuaHeapMb(): string -- 3 equivalent calls inferred from this helper
	local success, result = pcall(gcinfo)
	if success and result then
		return string.format("%.2f", result / 1024)
	end
	return "-1"
end

local function GetCorescriptMemory()
	local memoryPerformanceStatsItem = GetMemoryPerformanceStatsItem() -- inferred equivalent call
	if memoryPerformanceStatsItem then
		for _, statsItem in memoryPerformanceStatsItem:GetChildren() do
			if statsItem:IsA("StatsItem") and statsItem.DisplayName == "CoreScriptMemory" then
				return statsItem:GetValue()
			end
		end
	end

	return nil
end

local v = {
	eventName = "CorescriptMemory",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 7, 16 },
	throttlingPercentage = 10000,
	description = "Memory consumption for corescript, in MB",
	links = "https://docs.google.com/document/d/1BEOgxPzSelCLEHdrHdD_8Kh4ssIcGLlndDXrLmIBNmk",
}

local v2 = {
	eventName = "CorescriptSessionMaxMemory",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2025, 7, 16 },
	throttlingPercentage = 10000,
	description = "Maximum memory consumption for corescript in the session, in MB",
	links = "https://docs.google.com/document/d/1BEOgxPzSelCLEHdrHdD_8Kh4ssIcGLlndDXrLmIBNmk",
}

local v3 = {
	eventName = "CorescriptSessionAvgMemory",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 2026, 3, 4 },
	throttlingPercentage = 10000,
	description = "Average memory consumption for corescript in the session, in MB",
	links = "https://docs.google.com/document/d/1BEOgxPzSelCLEHdrHdD_8Kh4ssIcGLlndDXrLmIBNmk",
}

local _ = {
	ACTIVE = 1,
	PAUSED = 2,
	STOPPED = 3,
}

local class = {}
class.__index = class

function class.new(context: string?, memoryScope)
	return setmetatable({
		memoryMb = 0,
		maxMemoryMb = 0,
		avgMemoryMb = 0,
		sampleCount = 0,
		context = context,
		memoryScope = memoryScope,
		status = 2,
		loggingTask = nil,
	}, class)
end

function class:start()
	self.status = 1
	self.loggingTask = task.delay(duration, function()
		local corescriptMemory = GetCorescriptMemory()
		if corescriptMemory then
			self.maxMemoryMb = math.max(corescriptMemory, self.maxMemoryMb)
			self.sampleCount += 1
			self.avgMemoryMb += (corescriptMemory - self.avgMemoryMb) / self.sampleCount
			self:report(self.context, corescriptMemory)
		end
		if self.status == 1 then
			self:start()
		end
	end)
end

function class:pause()
	if self.loggingTask then
		task.cancel(self.loggingTask)
		self.loggingTask = nil
	end
	self.status = 2
end

function class:resume()
	if self.status == 2 then
		self:start()
	end
end

function class:destroy()
	if self.loggingTask then
		task.cancel(self.loggingTask)
		self.loggingTask = nil
	end
	self.status = 3
	if self.maxMemoryMb > 0 then
		self:reportMaxMemoryUsed(self.context, self.maxMemoryMb)
	end
	if self.sampleCount > 0 then
		self:reportAvgMemoryUsed(self.context, self.avgMemoryMb)
	end
end

function class:_buildCustomFields(context: string?)
	return {
		deviceTier = DeviceTier.GetDeviceMemoryTier(),
		context = context,
		memoryScope = self.memoryScope,
	}
end

function class:report(context, corescriptMemory)
	TelemetryService:LogStat(v, { customFields = self:_buildCustomFields(context) }, corescriptMemory)
end

function class:reportMaxMemoryUsed(context, maxMemoryMb)
	if self.memoryScope == MemoryScope.UniversalApp then
		return
	end
	TelemetryService:LogStat(
		v2,
		{ customFields = self:_buildCustomFields(context) },
		maxMemoryMb
	)
end

function class:reportAvgMemoryUsed(context, avgMemoryMb)
	if self.memoryScope == MemoryScope.UniversalApp then
		return
	end
	TelemetryService:LogStat(
		v3,
		{ customFields = self:_buildCustomFields(context) },
		avgMemoryMb
	)
end

function class.getSnapshot()
	local memoryPerformanceStatsItem = GetMemoryPerformanceStatsItem() -- inferred equivalent call
	if not memoryPerformanceStatsItem then
		return { luaHeapMb = GetLuaHeapMb() } -- inferred equivalent call
	end

	local state = {
		luaHeapMb = GetLuaHeapMb(), -- inferred equivalent call
		totalMemory = GetChildValue(memoryPerformanceStatsItem), -- inferred equivalent call
		coreMemory = GetChildValue(memoryPerformanceStatsItem, "CoreMemory"),
		placeMemory = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory"),
		placeLuaHeap = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#LuaHeap"),
		coreScriptMemory = GetChildValue(memoryPerformanceStatsItem, "CoreScriptMemory"),
		untrackedMemory = GetChildValue(memoryPerformanceStatsItem, "UntrackedMemory"),
	}

	if defineFastFlag then
		state.placeInstances = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Instances")
		state.placeSignals = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Signals")
		state.placeScript = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Script")
		state.placePhysicsCollision = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#PhysicsCollision")
		state.placeGraphicsSolidModels = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#GraphicsSolidModels")
		state.placeGraphicsMeshParts = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#GraphicsMeshParts")
		state.placeGraphicsParticles = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#GraphicsParticles")
		state.placeGraphicsTerrain = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#GraphicsTerrain")
		state.placeGraphicsTexture = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#GraphicsTexture")
		state.placeGraphicsTextureCharacter = GetChildValue(
			memoryPerformanceStatsItem,
			"PlaceMemory#GraphicsTextureCharacter"
		)
		state.placeSounds = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Sounds")
		state.placeTerrainVoxels = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#TerrainVoxels")
		state.placeGui = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Gui")
		state.placeAnimation = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Animation")
		state.placeNavigation = GetChildValue(memoryPerformanceStatsItem, "PlaceMemory#Navigation")

		state.coreRenderTarget = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/target")
		state.coreRenderGpuGeomMgr = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/gpu_geom_mgr")
		state.coreRenderTextureLocal = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/texture/local")
		state.coreRenderFonts = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/fonts")
		state.coreRenderLightgrid = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/lightgrid")
		state.coreGuiFontData = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#gui/FontData")
		state.coreRenderEnvmap = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/envmap")
		state.coreRenderShader = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/shader")
		state.coreRenderSystem = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#render/system")
		state.coreDynamicTexture = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#dynamic/texture")
		state.coreDynamicMesh = GetChildValue(memoryPerformanceStatsItem, "CoreMemory#dynamic/mesh")
	end

	return state
end

function class.getLuaHeapOnly()
	return { luaHeapMb = GetLuaHeapMb() } -- inferred equivalent call
end

local object

return function(context: string?, memoryScope)
	if not FFlagEnableCorescriptMemoryTracker then
		return nil
	end
	if not object then
		object = class.new(context, memoryScope)
	end

	return object
end