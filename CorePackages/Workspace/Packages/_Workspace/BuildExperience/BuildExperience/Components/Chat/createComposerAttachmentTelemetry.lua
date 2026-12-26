local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(BuildExperience.Chat.chatTypes)
local attachmentTelemetry = require(BuildExperience.Telemetry.attachmentTelemetry)
local getAttachmentEventParameters = require(BuildExperience.Telemetry.getAttachmentEventParameters)
local getImageAttachmentStatus = require(BuildExperience.Chat.getImageAttachmentStatus)
local getResourceAttachmentStatus = require(BuildExperience.Chat.getResourceAttachmentStatus)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local createComposerDictationTelemetry = require(script.Parent.createComposerDictationTelemetry)
local usePickFiles = require(script.Parent.usePickFiles)

local dict = {
	permission_denied = "NeedPermission",
	read_error = "ReadFailed",
}

local function createComposerAttachmentTelemetry(p)
	local function getGranularity() -- 3 equivalent calls inferred from this helper
		return if p.getGranularity ~= nil then p.getGranularity() else {}
	end

	local function send(p2, p3) -- 5 equivalent calls inferred from this helper
		p3.surface = p.surface
		sendBuildExperienceEvent(p2, getGranularity(), p3) -- inferred equivalent call
	end

	local function logCapturePickFinished(status: string, addedCount: number, availableCount: number) -- 2 equivalent calls inferred from this helper
		send("CHAT_ATTACHMENT_PICK_FINISHED", { -- inferred equivalent call
			source = "captures",
			status = status,
			addedCount = tostring(addedCount),
			availableCount = tostring(availableCount),
		})
	end

	return {
		logMenuOpen = function()
			send("CHAT_ATTACHMENT_MENU_OPEN", {}) -- inferred equivalent call
		end,
		logMenuDismissed = function()
			send("CHAT_ATTACHMENT_MENU_DISMISSED", {}) -- inferred equivalent call
		end,
		logMenuItemClick = function(item: string)
			send("CHAT_ATTACHMENT_MENU_ITEM_CLICK", { item = item }) -- inferred equivalent call
		end,
		logFilePickFinished = function(source: string, data)
			send("CHAT_ATTACHMENT_PICK_FINISHED", { -- inferred equivalent call
				source = source,
				status = data.status,
				addedCount = tostring(data.addedCount),
				truncated = tostring(data.truncated),
			})
		end,
		logCapturePickAtLimit = function()
			logCapturePickFinished("AtLimit", 0, 0) -- inferred equivalent call
		end,
		startCaptureGalleryPickTelemetry = function()
			local v
			local v2
			local done = false
			return {
				onInitialLoad = function(_, flag: boolean, key: string?)
					if not flag then
						v = key ~= nil and dict[key] or "ReadFailed"
					end
				end,
				confirm = function(p: number)
					v2 = p
				end,
				finish = function(p: number)
					if done then
						return
					end
					done = true

					logCapturePickFinished( -- inferred equivalent call
						v or v2 ~= nil and "Success" or "Cancelled",
						v2 or 0,
						if v ~= nil then 0 else p
					)
				end,
			}
		end,
		logImageRemoved = function(callback)
			attachmentTelemetry.get().logRemoved(
				getGranularity(), -- inferred equivalent call
				getAttachmentEventParameters.forImage(callback),
				getImageAttachmentStatus(callback)
			)
		end,
		logResourceRemoved = function(callback)
			attachmentTelemetry.get().logRemoved(
				getGranularity(), -- inferred equivalent call
				getAttachmentEventParameters.forResource(callback),
				getResourceAttachmentStatus(callback)
			)
		end,
	}
end

return createComposerAttachmentTelemetry