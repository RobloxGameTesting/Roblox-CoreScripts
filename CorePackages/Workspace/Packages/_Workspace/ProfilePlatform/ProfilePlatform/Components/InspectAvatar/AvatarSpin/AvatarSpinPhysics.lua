local TweenService = game:GetService("TweenService")

local AvatarSpinPhysics = {}
AvatarSpinPhysics.SNAP_TOLERANCE_DEGREES = 0.5
AvatarSpinPhysics.__index = AvatarSpinPhysics

function AvatarSpinPhysics.normalizeAngle(x: number): number
	return x % 360
end

function AvatarSpinPhysics.shortestDelta(a: number, b: number): number
	return (b - a + 180) % 360 - 180
end

function AvatarSpinPhysics.new(data)
	local self = {
		angle = if data and data.angle then data.angle else 0,
		velocity = 0,
		isDragging = false,
		mode = "idle",
		snap = not data or data.snap == nil or data.snap,
		degreesPerPixel = if data and data.degreesPerPixel then data.degreesPerPixel else 0.5,
		_target = 0,
		_tween = nil,
		_samples = {},
		_lastX = 0,
	}
	return setmetatable(self, AvatarSpinPhysics)
end

function AvatarSpinPhysics:dragStart(lastX: number, time: number)
	self.isDragging = true
	self.mode = "idle"
	self._tween = nil
	self.velocity = 0
	self._lastX = lastX
	self._samples = { { time = time, angle = self.angle } }
end

function AvatarSpinPhysics:dragMove(lastX: number, time: number)
	if not self.isDragging then
		return
	end
	self.angle += (lastX - self._lastX) * self.degreesPerPixel
	self._lastX = lastX
	table.insert(self._samples, { time = time, angle = self.angle })
	while #self._samples > 2 and time - self._samples[1].time > 0.1 do
		table.remove(self._samples, 1)
	end
end

function AvatarSpinPhysics:dragEnd(p: number)
	if not self.isDragging then
		return
	end
	self.isDragging = false
	local foundIndex = 1
	for i = #self._samples, 2, -1 do
		if self._samples[i].time - self._samples[i - 1].time > 0.05 then
			foundIndex = i
			break
		end
	end
	local sample = self._samples[foundIndex]
	local sample2 = self._samples[#self._samples]
	local value = 0
	if sample and sample2 and sample2.time - sample.time > 0.008 and p - sample2.time < 0.08 then
		value = (sample2.angle - sample.angle) / (sample2.time - sample.time)
	end
	self:release(math.clamp(value, -1440, 1440))
end

function AvatarSpinPhysics:release(velocity: number)
	self.velocity = velocity
	if self.snap then
		local sum = self.angle + velocity / 4
		local target = math.round(sum / 90) * 90
		if math.abs(sum - target) <= 30 then
			self.mode = "spring"
			self._target = target
			return
		end
	end
	self.mode = math.abs(velocity) > 1 and "inertia" or "idle"
end

function AvatarSpinPhysics:tweenBy(p: number, duration: number)
	self.isDragging = false
	self.velocity = 0
	self.mode = "tween"
	self._tween = {
		from = self.angle,
		to = self.angle + p,
		elapsed = 0,
		duration = math.max(duration, 0.001),
	}
end

function AvatarSpinPhysics:update(p: number): boolean
	if self.isDragging or self.mode == "idle" then
		return false
	end
	p = math.min(p, 0.1)
	local angle = self.angle
	if self.mode == "inertia" then
		local v = math.exp(p * -4)
		self.angle += self.velocity * (1 - v) / 4
		self.velocity *= v
		if math.abs(self.velocity) < 6 then
			self.velocity = 0
			self.mode = "idle"
		end
	elseif self.mode == "spring" then
		local v = p
		while v > 1e-6 do
			local clamped = math.min(v, 1 / 240)
			local difference = -90 * (self.angle - self._target) - 18.973665961010276 * self.velocity
			self.velocity += difference * clamped
			self.angle += self.velocity * clamped
			v -= clamped
		end

		if math.abs(self.angle - self._target) < 0.05 and math.abs(self.velocity) < 0.5 then
			self.angle = self._target
			self.velocity = 0
			self.mode = "idle"
		end
	elseif self.mode == "tween" then
		local tween = self._tween
		tween.elapsed += p
		local progress = math.clamp(tween.elapsed / tween.duration, 0, 1)
		local angle2 = self.angle
		self.angle = tween.from
			+ (tween.to - tween.from)
				* TweenService:GetValue(progress, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
		self.velocity = if p > 0 then (self.angle - angle2) / p else 0
		if progress >= 1 then
			self.angle = tween.to
			self.velocity = 0
			self.mode = "idle"
			self._tween = nil
		end
	end
	return self.angle ~= angle
end

function AvatarSpinPhysics:isSettled(): boolean
	return not self.isDragging and self.mode == "idle"
end

return AvatarSpinPhysics