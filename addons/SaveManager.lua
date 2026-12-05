--// ============================================================================
--// MONOBLOCK // OS - SAVE MANAGER ADDON (GITHUB + MOBILE EDITION)
--// Automatically saves/loads ALL Toggles, Sliders, Dropdowns, Inputs & Keys
--// Works both via writefile/readfile AND natively via Player Attributes
--// ============================================================================

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local SaveManager = {
	Folder = "MonoBlockOS",
	Library = nil,
	IgnoreIndexes = {},
	AutoloadName = "",
	Cache = {},
}

local hasFileApi = (type(writefile) == "function")
	and (type(readfile) == "function")
	and (type(isfolder) == "function")
	and (type(makefolder) == "function")
	and (type(listfiles) == "function")
	and (type(delfile) == "function")

SaveManager.StorageMode = hasFileApi and "DISK FILE" or "STUDIO ATTR"

function SaveManager:SetLibrary(lib)
	self.Library = lib
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
end

function SaveManager:SetIgnoreIndexes(list)
	for _, k in ipairs(list) do
		self.IgnoreIndexes[k] = true
	end
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		"ThemeManager_ThemeList",
		"SaveManager_ConfigName",
		"SaveManager_ConfigList",
		"SaveManager_JSONBox",
	})
end

function SaveManager:BuildFolderTree()
	if not hasFileApi then return end
	pcall(function()
		if not isfolder(self.Folder) then makefolder(self.Folder) end
		if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
	end)
end

function SaveManager:_ReadStore()
	local lp = Players.LocalPlayer
	if hasFileApi then
		self:BuildFolderTree()
		local out = {}
		pcall(function()
			for _, path in ipairs(listfiles(self.Folder .. "/configs")) do
				local name = path:match("([^/\\]+)%.json$")
				if name then
					local ok, dec = pcall(HttpService.JSONDecode, HttpService, readfile(path))
					if ok and type(dec) == "table" then out[name] = dec end
				end
			end
			local autoPath = self.Folder .. "/configs/autoload.txt"
			if type(isfile) == "function" and isfile(autoPath) then
				self.AutoloadName = readfile(autoPath) or ""
			end
		end)
		self.Cache = out
		return
	end

	if lp then
		local raw = lp:GetAttribute("MonoBlock_SaveConfigs")
		if type(raw) == "string" and #raw > 2 then
			local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok and type(dec) == "table" then self.Cache = dec end
		end
		local auto = lp:GetAttribute("MonoBlock_Autoload")
		if type(auto) == "string" then self.AutoloadName = auto end
	end
end

function SaveManager:_WriteAttr()
	local lp = Players.LocalPlayer
	if not lp then return end
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, self.Cache)
	if ok then lp:SetAttribute("MonoBlock_SaveConfigs", enc) end
	lp:SetAttribute("MonoBlock_Autoload", self.AutoloadName)
end

function SaveManager:SerializeCurrent()
	local lib = self.Library
	assert(lib, "[SaveManager] Call SaveManager:SetLibrary(Library) first!")
	local data = { objects = {} }

	for idx, toggle in pairs(lib.Toggles) do
		if not self.IgnoreIndexes[idx] then
			table.insert(data.objects, { type = "Toggle", idx = idx, value = toggle.Value })
		end
	end

	for idx, opt in pairs(lib.Options) do
		if not self.IgnoreIndexes[idx] then
			if opt.Type == "Slider" or opt.Type == "Dropdown" or opt.Type == "Input" then
				table.insert(data.objects, { type = opt.Type, idx = idx, value = opt.Value })
			elseif opt.Type == "KeyPicker" then
				table.insert(data.objects, { type = "KeyPicker", idx = idx, key = opt.Value, mode = opt.Mode })
			end
		end
	end
	return data
end

function SaveManager:ApplyData(data, silent)
	local lib = self.Library
	if type(data) ~= "table" or type(data.objects) ~= "table" then
		return false, "Invalid config format"
	end

	for _, item in ipairs(data.objects) do
		local idx = item.idx
		if not self.IgnoreIndexes[idx] then
			if item.type == "Toggle" and lib.Toggles[idx] then
				lib.Toggles[idx]:SetValue(item.value == true, silent)
			elseif item.type == "Slider" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "Dropdown" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "Input" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "KeyPicker" and lib.Options[idx] then
				lib.Options[idx]:SetValue({ item.key, item.mode })
			end
		end
	end
	return true
end

function SaveManager:Save(name)
	local clean = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" then return false, "Enter a config name" end
	local data = self:SerializeCurrent()
	self.Cache[clean] = data

	if hasFileApi then
		self:BuildFolderTree()
		local ok, enc = pcall(HttpService.JSONEncode, HttpService, data)
		if not ok then return false, "JSON encode error" end
		pcall(writefile, self.Folder .. "/configs/" .. clean .. ".json", enc)
	else
		self:_WriteAttr()
	end
	return true
end

function SaveManager:Load(name, silent)
	if not name or name == "" then return false, "Select a config" end
	self:_ReadStore()
	local data = self.Cache[name]
	if not data then return false, "Config not found" end
	return self:ApplyData(data, silent)
end

function SaveManager:Delete(name)
	if not name or not self.Cache[name] then return false, "Config not found" end
	self.Cache[name] = nil
	if self.AutoloadName == name then self.AutoloadName = "" end
	if hasFileApi then
		pcall(delfile, self.Folder .. "/configs/" .. name .. ".json")
		if self.AutoloadName == "" and type(isfile) == "function" and isfile(self.Folder .. "/configs/autoload.txt") then
			pcall(delfile, self.Folder .. "/configs/autoload.txt")
		end
	else
		self:_WriteAttr()
	end
	return true
end

function SaveManager:RefreshConfigList()
	self:_ReadStore()
	local names = {}
	for k in pairs(self.Cache) do table.insert(names, k) end
	table.sort(names)
	return names
end

function SaveManager:LoadAutoloadConfig()
	self:_ReadStore()
	if self.AutoloadName ~= "" then
		local ok = self:Load(self.AutoloadName, true)
		if ok and self.Library then
			self.Library:Notify("AUTOLOAD", "Loaded '" .. self.AutoloadName .. "'", 2.5)
		end
	end
end

function SaveManager:BuildConfigSection(tab)
	local Library = self.Library
	assert(Library, "[SaveManager] Call SaveManager:SetLibrary(Library) first!")

	local grp = tab:AddRightGroupbox("Configuration", "Save", "[CFG]")
	local nameInput = grp:AddInput("SaveManager_ConfigName", { Text = "CONFIG NAME", Placeholder = "MY_SETUP" })
	local listDrop = grp:AddDropdown("SaveManager_ConfigList", {
		Text = "CONFIG LIST", Values = self:RefreshConfigList(), AllowNull = true,
	})

	local autoLbl
	local function updateAutoText()
		if autoLbl then
			local nm = (self.AutoloadName ~= "") and self.AutoloadName or "NONE"
			autoLbl:SetText("AUTOLOAD : " .. nm)
		end
	end

	grp:AddButton({
		Text = "[ CREATE CONFIG ]", Sfx = "Ping",
		Func = function()
			local nm = (nameInput.Box and nameInput.Box.Text ~= "") and nameInput.Box.Text or nameInput.Value
			local ok, err = self:Save(nm)
			if ok then
				listDrop:SetValues(self:RefreshConfigList())
				listDrop:SetValue(nm, true)
				nameInput:SetValue("", true)
				Library:Notify("SAVED", "Created '" .. nm .. "'", 2.2)
			else
				Library:Notify("SAVE ERROR", err, 2.2)
			end
		end
	})

	grp:AddDivider("PROFILES")
	grp:AddButton({
		Text = "LOAD CFG", Sfx = "Toggle",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Load(sel, false)
			Library:Notify(ok and "LOADED" or "ERROR", ok and ("Applied '" .. sel .. "'") or err, 2.2)
		end
	}):AddButton({
		Text = "OVERWRITE", Sfx = "ClickHeavy",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Save(sel)
			Library:Notify(ok and "OVERWRITTEN" or "ERROR", ok and ("Updated '" .. sel .. "'") or err, 2.2)
		end
	})

	grp:AddButton({
		Text = "DELETE CFG", Sfx = "Back",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Delete(sel)
			if ok then
				listDrop:SetValues(self:RefreshConfigList())
				updateAutoText()
			end
			Library:Notify(ok and "DELETED" or "ERROR", ok and ("Removed '" .. sel .. "'") or err, 2.2)
		end
	}):AddButton({
		Text = "REFRESH",
		Func = function()
			listDrop:SetValues(self:RefreshConfigList())
			updateAutoText()
			Library:Notify("REFRESHED", "Config list updated.", 1.8)
		end
	})

	grp:AddDivider("AUTOLOAD & JSON")
	grp:AddButton({
		Text = "SET AUTOLOAD", Sfx = "Ping",
		Func = function()
			local sel = listDrop.Value
			if not sel or not self.Cache[sel] then Library:Notify("ERROR", "Select a config first.", 2.0) return end
			self.AutoloadName = sel
			if hasFileApi then
				self:BuildFolderTree()
				pcall(writefile, self.Folder .. "/configs/autoload.txt", sel)
			else
				self:_WriteAttr()
			end
			updateAutoText()
			Library:Notify("AUTOLOAD SET", "Will boot with '" .. sel .. "'", 2.2)
		end
	}):AddButton({
		Text = "CLR AUTOLOAD", Sfx = "Back",
		Func = function()
			self.AutoloadName = ""
			if hasFileApi and type(isfile) == "function" and isfile(self.Folder .. "/configs/autoload.txt") then
				pcall(delfile, self.Folder .. "/configs/autoload.txt")
			else
				self:_WriteAttr()
			end
			updateAutoText()
			Library:Notify("CLEARED", "Autoload disabled.", 2.0)
		end
	})

	autoLbl = grp:AddLabel({ Text = "AUTOLOAD : NONE", Muted = false })
	grp:AddLabel({ Text = "STORAGE  : " .. self.StorageMode, Muted = true })
	updateAutoText()

	local jsonBox = grp:AddInput("SaveManager_JSONBox", { Text = "CONFIG JSON", Placeholder = "PASTE OR EXPORT..." })
	grp:AddButton({
		Text = "EXPORT JSON",
		Func = function()
			local ok, enc = pcall(HttpService.JSONEncode, HttpService, self:SerializeCurrent())
			if ok then
				jsonBox:SetValue(enc, true)
				Library:Notify("EXPORTED", "Config JSON placed in box.", 2.2)
			end
		end
	}):AddButton({
		Text = "IMPORT JSON", Sfx = "Ping",
		Func = function()
			local raw = (jsonBox.Box and jsonBox.Box.Text ~= "") and jsonBox.Box.Text or jsonBox.Value
			local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok then
				self:ApplyData(dec, false)
				Library:Notify("IMPORTED", "Config applied from JSON!", 2.2)
			else
				Library:Notify("ERROR", "Invalid JSON string.", 2.2)
			end
		end
	})
end

return SaveManager
