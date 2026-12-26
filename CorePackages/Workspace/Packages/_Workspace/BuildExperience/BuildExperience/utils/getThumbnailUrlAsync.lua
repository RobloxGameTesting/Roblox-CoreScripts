local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Debug = CreatorAgentChat.debug

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local url = Url.THUMBNAILS_URL .. "v1/batch"

local function getThumbnailUrlAsync(p: number, value: string?)
	local size = value or "420x420"

	Debug.log("info", "thumbnail_url polling", { assetId = p })

	return Promise.new(function(resolve, reject)
		local count = 0

		local function poll(n: number)
			local fetched = fetch({
				method = "POST",
				url = url,
				body = {
					{
						targetId = p,
						type = "Asset",
						size = size,
						format = "Png",
					},
				},
				analyticsKey = "build-experience.get-thumbnail-url",
				decode = function(text)
					return text
				end,
			})

			asPromise(fetched)
				:andThen(function(p2)
					local data = p2 and p2.data
					if not data or #data == 0 then
						reject("No thumbnail data returned")
						return
					end

					local entry = data[1]
					if entry.state == "Completed" then
						Debug.log("info", "thumbnail_url completed", { assetId = p })
						resolve({ status = "completed", imageUrl = entry.imageUrl })
					elseif entry.state == "InReview" then
						count += 1
						if count >= 5 then
							Debug.log("warn", "thumbnail_url in_review timeout", { assetId = p })
							resolve({ status = "in_review", assetId = p })
						else
							task.delay(2, function()
								poll(n + 1)
							end)
						end
					elseif entry.state == "Pending" then
						if n >= 15 then
							Debug.log("warn", "thumbnail_url timed out", { assetId = p })
							reject("Thumbnail generation timed out")
						else
							task.delay(2, function()
								poll(n + 1)
							end)
						end
					else
						reject(`Thumbnail failed: {entry.state}`)
					end
				end)
				:catch(function(err)
					reject(err)
				end)
		end

		poll(1)
	end)
end

return getThumbnailUrlAsync