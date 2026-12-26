local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)
local FFlagBuildChatPasteAsAttachment = require(BuildExperience.Flags.FFlagBuildChatPasteAsAttachment)
local PromptQueueSenderTypes = require(script.Parent.PromptQueueSenderTypes)
local PromptQueueTypes = require(script.Parent.PromptQueueTypes)

local function trimMessage(text: string) -- 2 equivalent calls inferred from this helper
	return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

local function usePromptQueueComposerBridge(data)
	local setComposerText = data.setComposerText

	local v
	if data.hasComposerText ~= nil then
		v = data.hasComposerText
	else
		v = trimMessage(data.composerText:getValue()) ~= "" -- inferred equivalent call
	end

	local isComposerFilled = v or #data.composerImages > 0 or #data.composerResourceAttachments > 0

	local ref = React.useRef(data.composerImages)
	ref.current = data.composerImages
	local putBackInComposer = React.useCallback(
		function(items)
			local texts = {}
			local list = {}
			local resourceAttachments = {}
			for _, item in items do
				if string.match(item.text, "^%s*$") == nil then
					table.insert(texts, item.text)
				end
				if item.images ~= nil then
					for _, image in item.images do
						table.insert(list, { capture = image.capture, uri = image.uri, uploadStatus = "uploaded" })
					end
				end
				if item.resourceAttachments ~= nil then
					for _, resourceAttachment in item.resourceAttachments do
						table.insert(resourceAttachments, resourceAttachment)
					end
				end
			end
			if #texts > 0 then
				local value = data.composerText:getValue()
				local text = table.concat(texts, "\n")
				setComposerText(if trimMessage(value) == "" then text else `{text}\n\n{value}`) -- inferred equivalent call
			end
			if #list > 0 and data.setComposerImages ~= nil then
				local list2 = {}
				table.move(list, 1, #list, 1, list2)
				for _, v in ref.current do
					table.insert(list2, v)
				end
				ref.current = list2
				data.setComposerImages(list2)
			end
			local addComposerResourceAttachment = data.addComposerResourceAttachment
			if addComposerResourceAttachment ~= nil then
				for _, resourceAttachment in resourceAttachments do
					local uri
					if resourceAttachment.type == "resource_link" then
						uri = resourceAttachment.uri
					elseif resourceAttachment.resource ~= nil then
						uri = resourceAttachment.resource.uri
					end

					local findComposerResourceAttachmentIndexByUri = data.findComposerResourceAttachmentIndexByUri
					if
						uri == nil
						or findComposerResourceAttachmentIndexByUri == nil
						or findComposerResourceAttachmentIndexByUri(uri) == nil
					then
						addComposerResourceAttachment(resourceAttachment)
					end
				end
			end
		end,
		{
			data.composerText,
			data.composerImages,
			data.setComposerImages,
			data.addComposerResourceAttachment,
			data.findComposerResourceAttachmentIndexByUri,
			setComposerText,
		}
	)

	local readPrompt = React.useCallback(function(text: string)
		local images = {}
		for _, composerImage in data.composerImages do
			if
				composerImage.uri == nil
				or composerImage.uploadStatus == "uploading"
				or composerImage.uploadStatus == "failed"
			then
				return nil
			end
			table.insert(images, {
				uri = composerImage.uri,
				capture = composerImage.capture,
				previewContent = composerImage.previewContent,
				aspectRatio = composerImage.aspectRatio,
			})
		end
		local clone = table.clone(data.composerResourceAttachments)

		if
			FFlagBuildChatAttachTextFiles
			and chatTypes.hasPendingResourceAttachment(data.composerResourceAttachments)
		then
			return nil
		end

		local v
		if FFlagBuildChatAttachTextFiles then
			v = chatTypes.hasEmbeddedResourceAttachment(data.composerResourceAttachments)
		else
			v = FFlagBuildChatPasteAsAttachment and pastedTextAttachment.hasPastedText(
				data.composerResourceAttachments
			)
		end
		if text == "" and #images == 0 and not v then
			return nil
		end
		return { text = text, images = images, resourceAttachments = clone }
	end, { data.composerImages, data.composerResourceAttachments })

	local clearComposer = React.useCallback(
		function()
			data.setComposerText("")
			if data.setComposerImages ~= nil then
				data.setComposerImages({})
			end
			if data.clearComposerResourceAttachments ~= nil then
				data.clearComposerResourceAttachments()
			end
		end,
		{
			data.setComposerText,
			data.setComposerImages,
			data.clearComposerResourceAttachments,
		}
	)

	local focusComposer = React.useCallback(function()
		local current = data.textBoxRef.current
		if current ~= nil then
			task.defer(function()
				current.focus()
			end)
		end
	end, { data.textBoxRef })

	return {
		isComposerFilled = isComposerFilled,
		readPrompt = readPrompt,
		clearComposer = clearComposer,
		putBackInComposer = putBackInComposer,
		focusComposer = focusComposer,
	}
end

return usePromptQueueComposerBridge