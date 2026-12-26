local ContentProvider = game:GetService("ContentProvider")

local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrors = SduiCoreSystem.SduiErrors
local SduiLogger = SduiCoreSystem.SduiLogger
local SharedFlags = require(parent.SharedFlags)
local isRobloxContentUrl = require(SduiSharedUtilities.isRobloxContentUrl)

local function peek(p, key: string) -- 5 equivalent calls inferred from this helper
	return if type(p) == "table" then rawget(p, key) else nil
end

local function readSignal(callback) -- 2 equivalent calls inferred from this helper
	if type(callback) ~= "function" then
		return nil
	end
	local success, result = pcall(callback, false)
	return if success and type(result) == "table" then result.data else nil
end

local function readProp(data, key: string) -- 2 equivalent calls inferred from this helper
	local propSignals = data.propSignals
	if propSignals and propSignals[key] ~= nil then
		return readSignal(propSignals[key]) -- inferred equivalent call
	end
	local nestedComponentConfigs = data.nestedComponentConfigs
	if nestedComponentConfigs and nestedComponentConfigs[key] ~= nil then
		return nestedComponentConfigs[key]
	end
	local props = data.props
	return if props then props[key] else nil
end

local function isHidden(data): boolean -- 1 equivalent call inferred from this helper
	return readSignal(peek(data, "isComponentFilteredSignal")) == true -- inferred equivalent call
end

local function isFull(p): boolean -- 3 equivalent calls inferred from this helper
	return #p.urls >= p.maxImages
end

local visitConfig

local function visitList(node, state)
	state.listDepth += 1
	local v = if state.listDepth <= 2 then 8 else 4
	local v2 = 0
	for _, item in node do
		if isFull(state) or v2 >= v then -- inferred equivalent call
			break
		end

		if peek(item, "isBlank") ~= true then -- inferred equivalent call
			local len = #state.urls
			visitConfig(item, state)
			v2 = if len < #state.urls then 0 else v2 + 1
		end
	end
	state.listDepth -= 1
end

local function visitChildren(node, state)
	local componentPropNames = peek(node, "componentPropNames") -- inferred equivalent call
	if type(componentPropNames) ~= "table" then
		return
	end
	for _, componentPropName in componentPropNames do
		if isFull(state) then -- inferred equivalent call
			break
		end
		local prop = readProp(node, componentPropName) -- inferred equivalent call
		if type(prop) == "table" then
			if peek(prop, "clientHints") ~= nil then -- inferred equivalent call
				visitConfig(prop, state)
			else
				visitList(prop, state)
			end
		end
	end
end

function visitConfig(node, state)
	if isFull(state) then -- inferred equivalent call
		return
	end
	local clientHints = peek(node, "clientHints") -- inferred equivalent call
	if type(clientHints) ~= "table" or isHidden(node) then -- inferred equivalent call
		return
	end

	if clientHints.preload_image then
		local prop = readProp(node, "image") -- inferred equivalent call
		if isRobloxContentUrl(prop) and not state.seen[prop] then
			state.seen[prop] = true
			table.insert(state.urls, prop)
		end
		return
	end

	visitChildren(node, state)
end

local function collectPreloadImageUrls(items, maxImages: number)
	local state = {
		urls = {},
		seen = {},
		maxImages = maxImages,
		listDepth = 0,
	}
	visitList(items, state)
	return state.urls
end

local function reportFailure(p: string, message, name: string) -- 2 equivalent calls inferred from this helper
	SduiLogger.reportError(SduiErrors.SduiErrorType.FailedToProcessClientHints, {
		name = name,
		parserName = `preload_image.{p}`,
		message = tostring(message),
	}, name)
end

local dict = {}

local function preloadImages(p, key: string, name: string)
	local fIntHomeThumbnailPrefetchMaxEntries = SharedFlags.FIntHomeThumbnailPrefetchMaxEntries
	if fIntHomeThumbnailPrefetchMaxEntries <= 0 then
		return
	end

	dict[key] = p
	task.defer(function()
		if dict[key] ~= p then
			return
		end
		dict[key] = nil

		local success, result = pcall(collectPreloadImageUrls, p, fIntHomeThumbnailPrefetchMaxEntries)
		if not success then
			reportFailure("collectUrls", result, name) -- inferred equivalent call
			return
		end

		if #result == 0 then
			return
		end

		local imageLabels = table.create(#result)
		for k, image in result do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Image = image
			imageLabels[k] = imageLabel
		end
		local success2, result2 = pcall(function()
			ContentProvider:PreloadAsync(imageLabels)
		end)
		for _, imageLabel in imageLabels do
			imageLabel:Destroy()
		end
		if not success2 then
			reportFailure("PreloadAsync", result2, name) -- inferred equivalent call
		end
	end)
end

return {
	collectPreloadImageUrls = collectPreloadImageUrls,
	preloadImages = preloadImages,
}