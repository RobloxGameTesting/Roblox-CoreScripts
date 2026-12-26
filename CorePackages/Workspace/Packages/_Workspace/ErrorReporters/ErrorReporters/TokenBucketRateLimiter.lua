local TokenBucketRateLimiter = {}
TokenBucketRateLimiter.__index = TokenBucketRateLimiter

function TokenBucketRateLimiter.new(options)
	local self = setmetatable({}, TokenBucketRateLimiter)

	self.maxTokens = options.maxTokens
	self.refillRate = options.refillRate
	self.refillIntervalSeconds = options.refillIntervalSeconds
	self.currentTokens = options.initialTokens or options.maxTokens
	self.lastRefillTime = tick()

	if self.currentTokens > self.maxTokens then
		self.currentTokens = self.maxTokens
	end

	return self
end

function TokenBucketRateLimiter:refill()
	local now = tick()
	local elapsed = now - self.lastRefillTime

	if elapsed < 0 then
		self.lastRefillTime = now
		return
	end

	local progress = math.floor(elapsed / self.refillIntervalSeconds)

	if progress > 0 then
		local product = progress * self.refillRate

		self.currentTokens = math.min(
			self.maxTokens,
			self.currentTokens + product
		)

		self.lastRefillTime += progress * self.refillIntervalSeconds
	end
end

function TokenBucketRateLimiter:consume(value: number?): boolean
	local v = value or 1

	self:refill()

	if v <= self.currentTokens then
		self.currentTokens -= v
		return true
	end
	return false
end

function TokenBucketRateLimiter:getAvailableTokens()
	self:refill()
	return self.currentTokens
end

function TokenBucketRateLimiter:getMaxTokens()
	return self.maxTokens
end

function TokenBucketRateLimiter:hasTokensAvailable(): boolean
	return self:getAvailableTokens() > 0
end

function TokenBucketRateLimiter:reset()
	self.currentTokens = self.maxTokens
	self.lastRefillTime = tick()
end

function TokenBucketRateLimiter:toString(): string
	self:refill()

	return string.format(
		"TokenBucketRateLimiter{tokens=%d/%d, refillRate=%d/%ds, nextRefillIn=%.1fs}",
		self.currentTokens,
		self.maxTokens,
		self.refillRate,
		self.refillIntervalSeconds,
		self.refillIntervalSeconds - (tick() - self.lastRefillTime) % self.refillIntervalSeconds
	)
end

return TokenBucketRateLimiter