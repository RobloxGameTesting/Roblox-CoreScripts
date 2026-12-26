local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")
local NotificationService = game:GetService("NotificationService")
local BuildExperiencePlaytestLaunch = script:FindFirstAncestor("BuildExperiencePlaytestLaunch")
local SharedFlags = require(BuildExperiencePlaytestLaunch.Parent.SharedFlags)
local FFlagBuildExperienceLibrary = SharedFlags.FFlagBuildExperienceLibrary
local FFlagBuildExperienceLibraryAppTheme = SharedFlags.FFlagBuildExperienceLibraryAppTheme
local FFlagBuildModeLaunchKeepsWrittenPayload = require(BuildExperiencePlaytestLaunch.Flags.FFlagBuildModeLaunchKeepsWrittenPayload)

local function normalizeSelectedTheme(selectedTheme): string? -- 2 equivalent calls inferred from this helper
	if type(selectedTheme) == "string" then
		local lowerSelectedTheme = string.lower(selectedTheme)
		if lowerSelectedTheme == "light" or lowerSelectedTheme == "dark" then
			return lowerSelectedTheme
		end
	end
	return nil
end

local function normalizeThemeName(themeName) -- 1 equivalent call inferred from this helper
	return if type(themeName) == "string" and themeName ~= "" then themeName else nil
end

local function getGamePlaceId()
	return game.PlaceId
end

local BuildModeLaunch = {}
BuildModeLaunch.__index = BuildModeLaunch

function BuildModeLaunch.new(getCurrentPlaceId)
	local self = {
		cachedResult = nil,
		cachedSelectedTheme = nil,
		cachedThemeName = nil,
		appThemeName = nil,
		cachedChatSessionId = nil,
		cachedChatPlaceId = nil,
		cachedTeamTestPlaceId = nil,
		getCurrentPlaceId = getCurrentPlaceId or getGamePlaceId,
	}
	return setmetatable(self, BuildModeLaunch)
end

function BuildModeLaunch:set(chatSessionId: string?, value: number?, flag: boolean?)
	local value2 = { hasBuildMode = true }
	if flag then
		value2.teamTestPlaceId = value
	end
	if FFlagBuildExperienceLibrary then
		local cachedSelectedTheme
		if FFlagBuildExperienceLibraryAppTheme and self.appThemeName == nil then
			cachedSelectedTheme = self.cachedSelectedTheme
		end

		self.cachedSelectedTheme = cachedSelectedTheme
			or normalizeSelectedTheme(NotificationService.SelectedTheme) -- inferred equivalent call
			or self.cachedSelectedTheme
		value2.selectedTheme = self.cachedSelectedTheme
		if FFlagBuildExperienceLibraryAppTheme then
			self.cachedThemeName = self.appThemeName or self.cachedThemeName
			value2.themeName = self.cachedThemeName
		end
		value2.chatSessionId = chatSessionId
		value2.chatPlaceId = value
	end
	if FFlagBuildModeLaunchKeepsWrittenPayload then
		value2.targetPlaceId = value
		self.cachedResult = true
		self.cachedTeamTestPlaceId = value2.teamTestPlaceId
		if FFlagBuildExperienceLibrary then
			self.cachedChatSessionId = if chatSessionId ~= "" and value ~= nil then chatSessionId else nil
			self.cachedChatPlaceId = if self.cachedChatSessionId ~= nil then value else nil
		end
	else
		self.cachedResult = nil
	end
	MemStorageService:SetItem("BuildExperienceLaunchData", HttpService:JSONEncode(value2))
end

function BuildModeLaunch:clear()
	self.cachedResult = nil
	MemStorageService:SetItem("BuildExperienceLaunchData", "")
end

function BuildModeLaunch:hasBuildMode()
	if self.cachedResult ~= nil then
		return self.cachedResult
	end

	if FFlagBuildExperienceLibrary then
		self.cachedSelectedTheme = nil
		if FFlagBuildExperienceLibraryAppTheme then
			self.cachedThemeName = nil
		end
		self.cachedChatSessionId = nil
		self.cachedChatPlaceId = nil
	end
	self.cachedTeamTestPlaceId = nil
	local buildExperienceLaunchData = MemStorageService:GetItem("BuildExperienceLaunchData")
	if buildExperienceLaunchData == "" then
		self.cachedResult = false
		return false
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, buildExperienceLaunchData)
	if not success or type(result) ~= "table" then
		self.cachedResult = false
		return false
	end

	MemStorageService:SetItem("BuildExperienceLaunchData", "")
	self.cachedResult = result.hasBuildMode == true

	if
		FFlagBuildModeLaunchKeepsWrittenPayload
		and type(result.targetPlaceId) == "number"
		and result.targetPlaceId ~= self.getCurrentPlaceId()
	then
		self.cachedResult = false
	end
	if self.cachedResult and type(result.teamTestPlaceId) == "number" then
		self.cachedTeamTestPlaceId = result.teamTestPlaceId
	end
	if FFlagBuildExperienceLibrary and self.cachedResult then
		self.cachedSelectedTheme = normalizeSelectedTheme(result.selectedTheme) -- inferred equivalent call
		if FFlagBuildExperienceLibraryAppTheme then
			self.cachedThemeName = normalizeThemeName(result.themeName) -- inferred equivalent call
		end

		if
			type(result.chatSessionId) == "string"
			and result.chatSessionId ~= ""
			and type(result.chatPlaceId) == "number"
		then
			self.cachedChatSessionId = result.chatSessionId
			self.cachedChatPlaceId = result.chatPlaceId
		end
	end
	return self.cachedResult
end

function BuildModeLaunch:applyViewerTheme()
	self:hasBuildMode()
	if self.cachedSelectedTheme ~= nil then
		NotificationService.SelectedTheme = self.cachedSelectedTheme
	end
end

function BuildModeLaunch:setAppThemeName(appThemeName: string?)
	self.appThemeName = appThemeName
end

function BuildModeLaunch:getLaunchSelectedTheme()
	return self.cachedSelectedTheme
end

function BuildModeLaunch:getLaunchThemeName()
	return self.cachedThemeName
end

function BuildModeLaunch:getChatSessionId(cachedChatPlaceId: number)
	self:hasBuildMode()
	return if self.cachedChatPlaceId == cachedChatPlaceId then self.cachedChatSessionId else nil
end

function BuildModeLaunch:getTeamTestPlaceId()
	self:hasBuildMode()
	return self.cachedTeamTestPlaceId
end

return BuildModeLaunch