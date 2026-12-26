local parent = script:FindFirstAncestor("GraphQLServer").Parent
local DataLoader = require(parent.DataLoader)
local dataLoader = DataLoader.DataLoader
local Cryo = require(parent.Cryo)
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile

local UserProfileConnector = require(script.Parent.Parent.connectors.UserProfileConnector)
local fetchProfilesByIds = UserProfileConnector.fetchProfilesByIds

local UserProfilesDataLoader = {}
UserProfilesDataLoader.__index = UserProfilesDataLoader

local defineFastInt = game:DefineFastInt("UserProfilesDataLoaderClearTime_v1", 15)
local getFFlagRemoveDataLoaderTimer = require(parent.SharedFlags).getFFlagRemoveDataLoaderTimer

function UserProfilesDataLoader.new()
	local self = {}
	self.loader = nil
	self.lastTime = 0
	self.fieldsSet = {}
	self.loadersByFields = {}
	self.dataLoaderOptions = {
		batchSize = 50,
		batchDelay = 0,
	}

	setmetatable(self, UserProfilesDataLoader)
	return self
end

function convertToSet(items)
	local result = {}
	for _, item in items do
		result[item] = true
	end
	return result
end

function UserProfilesDataLoader:getFields()
	local fields = {}
	for field, _ in self.fieldsSet do
		table.insert(fields, field)
	end
	return fields
end

function UserProfilesDataLoader:makeDataLoader(p, items, p2)
	self.fieldsSet = Cryo.Dictionary.join(self.fieldsSet, convertToSet(items))
	local v = p2 or self.dataLoaderOptions
	return dataLoader.new(function(resolve)
		return fetchProfilesByIds(
			resolve,
			if FFlagUserProfilePlatformProfile then items else self:getFields(),
			p
		)
	end, {
		cache = true,
		maxBatchSize = v.batchSize,
		batchScheduleFn = function(callback)
			task.delay(v.batchDelay, callback)
		end,
	})
end

function UserProfilesDataLoader:getLoader(p, items, p2)
	if FFlagUserProfilePlatformProfile then
		local clone = table.clone(items)
		table.sort(clone)
		local text = table.concat(clone, ",")
		local now = os.clock()
		local loadersByField = self.loadersByFields[text]
		if
			not loadersByField
			or not getFFlagRemoveDataLoaderTimer() and now - loadersByField.lastTime > defineFastInt
		then
			local dataLoader = self:makeDataLoader(p, clone, p2)
			self.loadersByFields[text] = { loader = dataLoader, lastTime = now }
			return dataLoader
		end
		return loadersByField.loader
	end
	self.fieldsSet = Cryo.Dictionary.join(self.fieldsSet, convertToSet(items))
	local now = os.clock()
	local flag = not getFFlagRemoveDataLoaderTimer() and now - self.lastTime > defineFastInt
	if not self.loader or flag then
		self.lastTime = now
		self.loader = self:makeDataLoader(p, items, p2)
	end
	return self.loader
end

return UserProfilesDataLoader