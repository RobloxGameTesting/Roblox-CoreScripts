local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local ChallengeParameters = require(GenericChallenges.Types.ChallengeParameters)
local BuildHybridCallback = require(script.Parent.BuildHybridCallback)
local getLocalizedTitle = require(GenericChallenges.Utils.getLocalizedTitle)
local ChallengeWebView = require(script.Parent.ChallengeWebView)
local ChallengeError = require(script.Parent.ChallengeError)
local InitializeHybridCallback = require(script.Parent.InitializeHybridCallback)
local constants = require(GenericChallenges.Utils.constants)
local BuildCredentialsProtocolHook = require(script.Parent.Hooks.BuildCredentialsProtocolHook)
local ErrorKind = require(GenericChallenges.Types.ErrorKind)
local completionDataToRawHeaders = require(GenericChallenges.Utils.completionDataToRawHeaders)
local defineFastFlag = game:DefineFastFlag("EnableRejectPromiseOnWebviewClosed", false)

local parent = GenericChallenges.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

return function(data)
	if data.rawResponseHeaders ~= nil then
		assert(data.retryRequestCallback ~= nil, "Retry request callback must be defined for generic handling")
		assert(data.resolve ~= nil, "Promise resolution method must be provided for generic handling")
		assert(data.reject ~= nil, "Promise rejection method must be provided for generic handling")
		local challengeWebView = ChallengeWebView.new({
			title = getLocalizedTitle(data.title),
			rawResponseHeaders = data.rawResponseHeaders,
			modal = data.renderWebViewInModal,
		})

		if defineFastFlag then
			local challengeType = data.rawResponseHeaders[constants.challengeTypeHeader]
			local challengeId = data.rawResponseHeaders[constants.challengeIdHeader]

			local flag = false
			challengeWebView:setHybridCallback(BuildHybridCallback({
				Hooks = { BuildCredentialsProtocolHook() },
				OnChallengeLoadFailed = function(_)
					if data.challengeErrorCallback ~= nil then
						data.challengeErrorCallback()
					end
					data.reject(ChallengeError.new(ErrorKind.LoadFailed, {
						challengeType = challengeType,
					}))
					challengeWebView:close()
				end,
				OnChallengeInvalidated = function(p)
					if data.challengeErrorCallback ~= nil and p.data ~= nil then
						data.challengeErrorCallback(p.data)
					end
					data.reject(ChallengeError.new(ErrorKind.Invalidated, p.data))
					challengeWebView:close()
				end,
				OnChallengeDisplayed = function(_)
					challengeWebView:setVisible(true)
				end,
				OnChallengeCompleted = function(p)
					if p.data ~= nil and p.data.challengeType ~= nil and p.data.metadata ~= nil then
						data.resolve(data.retryRequestCallback(completionDataToRawHeaders({
							challengeId = challengeId,
							challengeType = p.data.challengeType,
							metadata = p.data.metadata,
						})))
					end
					flag = true
					challengeWebView:close()
				end,
			}))

			challengeWebView:setCloseCallback(function()
				if not flag then
					data.reject(ChallengeError.new(ErrorKind.Invalidated, {
						challengeType = challengeType,
					}))
				end
			end)
		else
			challengeWebView:setHybridCallback(InitializeHybridCallback(
				data.rawResponseHeaders[constants.challengeIdHeader],
				data.rawResponseHeaders[constants.challengeTypeHeader],
				challengeWebView,
				data.retryRequestCallback,
				data.challengeErrorCallback,
				data.resolve,
				data.reject
			))
		end

		challengeWebView:open()
	else
		assert(data.callbacks ~= nil, "Callbacks must be specified in manual challenge mode")
		assert(data.challengeParameters ~= nil, "Challenge parameters must be specified in manual challenge mode")
		assert(data.challengeType ~= nil, "Challenge type must be specified in manual challenge mode")
		local challengeWebView = ChallengeWebView.new({
			title = getLocalizedTitle(data.title),
			challengeType = data.challengeType,
			challengeParameters = data.challengeParameters,
			modal = data.renderWebViewInModal,
		})
		local flag = false
		challengeWebView:setHybridCallback(BuildHybridCallback({
			Hooks = { BuildCredentialsProtocolHook() },
			OnChallengeLoadFailed = function(p)
				data.callbacks.OnChallengeLoadFailed(p)
				challengeWebView:close()
			end,
			OnChallengeInvalidated = function(p)
				data.callbacks.OnChallengeInvalidated(p)
				challengeWebView:close()
			end,
			OnChallengeCompleted = function(p)
				flag = true
				data.callbacks.OnChallengeCompleted(p)
				challengeWebView:close()
			end,
		}))
		challengeWebView:setCloseCallback(function()
			if not flag and data.callbacks.OnChallengeAbandoned ~= nil then
				data.callbacks.OnChallengeAbandoned()
			end
		end)
		if data.onWebViewOpen ~= nil then
			challengeWebView:setOpenCallback(data.onWebViewOpen)
		end
		challengeWebView:open()
	end
end