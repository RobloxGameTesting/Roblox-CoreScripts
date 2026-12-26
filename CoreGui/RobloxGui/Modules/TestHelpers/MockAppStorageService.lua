local MockAppStorageService = {}
MockAppStorageService.__index = MockAppStorageService

function MockAppStorageService.new(options)
	local options2 = options or {}

	setmetatable(options2, { __index = MockAppStorageService })
	return options2
end

function MockAppStorageService:GetItem(key)
	return self[key]
end

function MockAppStorageService:SetItem(key, p)
	self[key] = tostring(p)
end

function MockAppStorageService:flush() end

return MockAppStorageService