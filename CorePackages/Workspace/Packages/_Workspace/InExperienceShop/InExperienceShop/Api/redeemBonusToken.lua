local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url
local Errors = require(script.Parent.Errors)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)
local FIntRedeemBonusTokenTimeoutMs = require(InExperienceShop.Flags.FIntRedeemBonusTokenTimeoutMs)

local text = Url.APIS_URL .. "payments-bonus-service/v1/redeem-bonus-token"

local function httpStatusCodeFromError(result): number? -- 1 equivalent call inferred from this helper
	return tonumber(string.match(tostring(result), "HTTP (%d%d%d)"))
end

local function redeemBonusToken(bonusJwt: string, universeId: number)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local flag = false
			local function settleResolve(paymentSessionId: string) -- 1 equivalent call inferred from this helper
				if flag then
					return
				end
				flag = true
				resolve(paymentSessionId)
			end
			local function settleReject(err) -- 5 equivalent calls inferred from this helper
				if flag then
					return
				end
				flag = true
				reject(err)
			end

			if FIntRedeemBonusTokenTimeoutMs > 0 then
				task.delay(FIntRedeemBonusTokenTimeoutMs / 1000, function()
					if flag then
						return
					end
					ShopDebugLogger.logLazy(function()
						return "redeemBonusToken: timed out after " .. FIntRedeemBonusTokenTimeoutMs .. "ms"
					end)

					settleReject(Errors.networkError("redeemBonusToken: timed out", FIntRedeemBonusTokenTimeoutMs)) -- inferred equivalent call
				end)
			end

			local value = {
				bonusJwt = bonusJwt,
				universeId = universeId,
			}

			ShopDebugLogger.logLazy(function()
				return "redeemBonusToken: POST universeId=" .. universeId
			end)
			local result = ShopDebugLogger.startTimer()

			local success, result2 = pcall(function()
				return HttpRbxApiService:PostAsyncFullUrl(text, HttpService:JSONEncode(value))
			end)
			if not success then
				ShopDebugLogger.logElapsed("redeemBonusToken: HTTP error", result)
				ShopDebugLogger.logLazy(function()
					return "redeemBonusToken: HTTP error detail=" .. tostring(result2)
				end)

				if httpStatusCodeFromError(result2) == 400 then -- inferred equivalent call
					settleReject(Errors.badRequestError("redeemBonusToken: HTTP 400", result2)) -- inferred equivalent call
					return
				end
				settleReject(Errors.networkError("redeemBonusToken: HTTP request failed", result2)) -- inferred equivalent call
				return
			end

			ShopDebugLogger.logElapsed("redeemBonusToken: HTTP response received", result)

			local success2, result3 = pcall(function()
				return HttpService:JSONDecode(result2)
			end)
			if not success2 then
				ShopDebugLogger.logLazy(function()
					return "redeemBonusToken: JSON parse error=" .. tostring(result3)
				end)

				settleReject(Errors.parseError("redeemBonusToken: response body is not valid JSON", result3)) -- inferred equivalent call

				return
			end

			local paymentSessionId = if typeof(result3) == "table" then result3.paymentSessionId else nil
			if typeof(paymentSessionId) ~= "string" or paymentSessionId == "" then
				ShopDebugLogger.log("redeemBonusToken: schema error, missing paymentSessionId")

				settleReject(Errors.schemaError( -- inferred equivalent call
					"redeemBonusToken: malformed response, expected { paymentSessionId = string }",
					result3
				))

				return
			end

			ShopDebugLogger.log("redeemBonusToken: success")
			settleResolve(paymentSessionId) -- inferred equivalent call
		end)
	end)
end

return redeemBonusToken