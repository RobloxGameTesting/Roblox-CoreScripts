local createFakeSignal = require(script.Parent.createFakeSignal)

local FakeFaceAnimatorService = {}
FakeFaceAnimatorService.__index = FakeFaceAnimatorService

function FakeFaceAnimatorService.new()
	return setmetatable({
		VideoAnimationEnabled = false,
		AudioAnimationEnabled = false,
		_signals = {},
	}, FakeFaceAnimatorService)
end

function FakeFaceAnimatorService:GetPropertyChangedSignal(key)
	if not self._signals[key] then
		self._signals[key] = createFakeSignal()
	end
	return self._signals[key]
end

function FakeFaceAnimatorService:set(key, value)
	if self[key] == value then
		return
	end
	self[key] = value
	local signal = self._signals[key]
	if signal then
		signal:Fire()
	end
end

function FakeFaceAnimatorService:getListenerCount(key)
	local signal = self._signals[key]
	return if signal then signal:getListenerCount() else 0
end

return FakeFaceAnimatorService