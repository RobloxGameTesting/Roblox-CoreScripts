local MockAppStorageService = {}
MockAppStorageService.__index = MockAppStorageService

function MockAppStorageService.new(privateValues)
	return setmetatable({ _privateValues = table.clone(privateValues) }, MockAppStorageService)
end

function MockAppStorageService:GetItem(key)
	return self._privateValues[key]
end

function MockAppStorageService:SetItem(key, privateValue)
	self._privateValues[key] = privateValue
end

function MockAppStorageService:Flush() end

function MockAppStorageService:_DeepEquals(items): boolean
	for k, item in items do
		if self._privateValues[k] ~= item then
			return false
		end
	end

	return true
end

return MockAppStorageService