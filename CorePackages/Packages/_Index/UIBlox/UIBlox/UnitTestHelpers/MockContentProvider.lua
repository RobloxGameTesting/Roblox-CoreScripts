local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Roact = require(parent3.Roact)

local class = {}
class.__index = class
function class.new(callback)
	local self = {}

	setmetatable(self, { __index = class })
	self.callback = callback
	self.connected = true
	self.isMock = 231
	return self
end

function class:Fire(p)
	if self.connected then
		self.callback(p)
	end
end

function class:Disconnect()
	self.connected = false
end

local class2 = {}
class2.__index = class2
function class2.new()
	local self = {}

	setmetatable(self, { __index = class2 })
	self.connections = {}
	return self
end

function class2:Connect(callback)
	local connection = class.new(callback)
	table.insert(self.connections, connection)
	return connection
end

function class2:Fire(p)
	for _, connection in self.connections do
		connection:Fire(p)
	end
end

local MockContentProvider = {}
MockContentProvider.__index = MockContentProvider
function MockContentProvider.new(
	ultimatelySuccessfulContentIds,
	ultimatelyTimedOutContentIds,
	ultimatelyFailedContentIds
)
	local self = {}

	setmetatable(self, { __index = MockContentProvider })
	self.mockContentProviderProceedWithLoad = false
	self.contentResolved = false
	self.assetFetchStatuses = {}
	self.signals = {}
	self.preloadAsyncCalled = false
	self.isMock = true
	self.ultimatelySuccessfulContentIds = ultimatelySuccessfulContentIds or {}
	self.ultimatelyTimedOutContentIds = ultimatelyTimedOutContentIds or {}
	self.ultimatelyFailedContentIds = ultimatelyFailedContentIds or {}
	return self
end

function MockContentProvider:mockReload(p, p2)
	self.mockContentProviderProceedWithLoad = false
	p2 = p2 or Enum.AssetFetchStatus.Success
	self:_staggeredProgress(nil, p, p2)
end

function MockContentProvider:proceedWithLoad()
	self.mockContentProviderProceedWithLoad = true
	Roact.act(function()
		task.wait(0.1)
	end)
end

function MockContentProvider:_setAssetFetchStatus(key, assetFetchStatus)
	self.assetFetchStatuses[key] = assetFetchStatus
	if self.signals[key] then
		self.signals[key]:Fire(assetFetchStatus)
	end
end

function MockContentProvider:_staggeredProgress(callback, p, assetFetchStatus)
	self.contentResolved = false

	task.spawn(function()
		while true do
			if self.mockContentProviderProceedWithLoad then
				if self.contentResolved then
					self:_setAssetFetchStatus(p, assetFetchStatus)
					if callback then
						callback(p, assetFetchStatus)
					end
					self.mockContentProviderProceedWithLoad = false
					return
				end

				self:_setAssetFetchStatus(p, Enum.AssetFetchStatus.Loading)
				if callback then
					callback(p, Enum.AssetFetchStatus.Loading)
				end
				self.contentResolved = true
				self.mockContentProviderProceedWithLoad = false
			end

			task.wait()
		end
	end)
end

function MockContentProvider:_makeMockSignal()
	local mockSignal = class2.new()
	return mockSignal
end

function MockContentProvider:GetAssetFetchStatusChangedSignal(key)
	if self.signals[key] == nil then
		self.signals[key] = self:_makeMockSignal()
	end
	return self.signals[key]
end

function MockContentProvider:GetAssetFetchStatus(key)
	if self.assetFetchStatuses[key] ~= nil then
		return self.assetFetchStatuses[key]
	end
	return Enum.AssetFetchStatus.None
end

function MockContentProvider:PreloadAsync(list, callback)
	self.preloadAsyncCalled = true
	for _, item in ipairs(list) do
		if self.ultimatelySuccessfulContentIds[item] then
			self:_staggeredProgress(callback, item, Enum.AssetFetchStatus.Success)
		elseif self.ultimatelyTimedOutContentIds[item] then
			self:_staggeredProgress(callback, item, Enum.AssetFetchStatus.TimedOut)
		elseif self.ultimatelyFailedContentIds[item] then
			self:_staggeredProgress(callback, item, Enum.AssetFetchStatus.Failure)
		else
			task.delay(0, function()
				self:_setAssetFetchStatus(item, Enum.AssetFetchStatus.Success)
				if callback then
					callback(item, Enum.AssetFetchStatus.Success)
				end
			end)
		end
	end
end

return MockContentProvider