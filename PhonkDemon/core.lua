--------начало настроек

number_of_tracks = 10 ---количество треков в папке tracks 10 фонков у меня.
fading = 0.75 ---процент громкости музыки, когда она немного затихает
local list_of_spells = { -- можно вписать сюда свои ауры. Даже если вы не воин  сюда вписываем свои спелы через заяптую
    --------------warrior
    "Вихрь клинков",
    "Возмездие",
    "Безрассудство",
    "Глухая оборона",
    --------------paladin
    "Гнев карателя", -- для пала например чтобы под крылья фонк играл
    -- "Божественный щит",
    -- "Божественная защита",
    -- "Длань свободы",
    --------------druid
    -- "Звездопад",
    -- "Берсерк",
    --------------priest
    -- "Слияние с Тьмой",
    -- "Подавление боли",
    --------------mage
    -- "Стылая кровь",
    "Ледяная глыба" -- вот маг чтобы в глыбе откисал по фонк. в конце списка обязательно запятую убрать. ну и сохранить
    --------------hunter
    -- "Сдерживание",
    -- "Быстрая стрельба",
    --------------rogue
    -- "Танец теней",
    -- "Череда убийств",
    -- "Ускользание",
    -- "Плащ теней",
    --------------death knight
    -- "Незыблемость льда",
    -- "Антимагический панцирь"
}

local list_of_songs = {
}
song_durations_list = { --- указать длительность всех треков в секундах. Дополнительно вычесть 10 секунд на всякий случай
    114,
    54,
    129,
    114,
    113,
    135, -- ну и тут просто сколько секунд действует ваш трек. Вычитайте 10 секунд чтобы не было багов.
    110,
    104,
    113,
    96 -- ну и всо. Песни в формате mp3
}

-----------конец настроек

----подгружаем все треки в list_of_songs

isMusicPlayingNow = false



local function song_adder()
    for i = 1, number_of_tracks do
        local path = "InterFace\\AddOns\\PhonkDemon\\tracks\\track"
        path = path .. tostring(i) .. ".mp3"
        -- local isTrack, soundHandler = PlaySoundFile(path)
        -- print(isTrack, path)
        table.insert(list_of_songs,path)
    end
end












local buffTable = {} -- табличка с текущими нужными баффами
local function buffNameComparer(name)
    for i = 1, #list_of_spells do
        if name == list_of_spells[i] then
            table.insert(buffTable, name)
        end
    end
end

local trottler = 0
local fade = 0
local function fader(self, elapsed)
    trottler = trottler + elapsed
    if trottler > 0.5 then
        trottler = 0
        -- print(GetCVar("Sound_MusicVolume"))
        if tonumber(GetCVar("Sound_MusicVolume")) > fade then
            SetCVar("Sound_MusicVolume", tonumber(GetCVar("Sound_MusicVolume")) - 0.07)
        else
            self:SetScript("OnUpdate",nil) -- поидее наш скрипт отработал, здесь его можно выключать. А потом ставить новый фейд
            -- print("фейдер выключен")
            if tonumber(GetCVar("Sound_MusicVolume")) <= 0 then
                StopMusic()
                isMusicPlayingNow = false
            end
        end
    end
end

local fadeFrame = CreateFrame("Frame")
-- fadeFrame:SetScript("OnUpdate",fader) -- отключить эту шайтан машину потом.



local randomid = nil
local function turnOnMusic()
    randomid = math.random(1,number_of_tracks)
    -- print("результат рандома -", randomid)
    PlayMusic("InterFace\\AddOns\\PhonkDemon\\tracks\\track" .. tostring(randomid) .. ".mp3")
    isMusicPlayingNow = true
    SetCVar("Sound_MusicVolume", 1)
    fadeFrame:SetScript("OnUpdate",nil)
end

local function setfade(value)
    fade = value
    -- print("превызов фейдера")
    fadeFrame:SetScript("OnUpdate",fader)
    -- print("поствызов фейдера")
end

-----------программируем выключалку по времени randomid


timehandlertime = 0
local function timeHandler(self, elapsed)
    if randomid ~= nil then
        timehandlertime = timehandlertime + elapsed
        -- print(song_durations_list[randomid],timehandlertime, GetCVar("Sound_MusicVolume"))
        if timehandlertime > song_durations_list[randomid]  then
            timehandlertime = 0
            -- fadeFrame:SetScript("OnUpdate",nil)
            self:SetScript("OnUpdate",nil)
            setfade(0)
            isMusicPlayingNow = false
        end
    end
end





local timeHandlerFrame = CreateFrame("Frame")
-- timeHandlerFrame:SetScript("OnUpdate", timeHandler)


--------------------------на выход из боя


local function exitCombat(self, event)
    if event == "PLAYER_REGEN_ENABLED" then
        -- print("Бой выключен")
        setfade(0)
        isMusicPlayingNow = false
        timeHandlerFrame:SetScript("OnUpdate", nil)
        timehandlertime = 0
    end
end



exitCombatFrame = CreateFrame("Frame")
exitCombatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
exitCombatFrame:SetScript("OnEvent", exitCombat)





local function buffFinder(self, event, unit)
    buffTable = {}
    
    for i = 1, 20 do
        local name, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, spellid = UnitBuff("player",i)
        buffNameComparer(name)
    end
    -- print("BufFinder, играет ли музыка?", isMusicPlayingNow, "кол-во баффтейблов", #buffTable, "randomid", randomid)
    if isMusicPlayingNow == false then
        if isMusicPlayingNow == false and #buffTable ~= 0 then
            turnOnMusic()
            timeHandlerFrame:SetScript("OnUpdate", timeHandler)
            --запуск музыки, громкость 100
        end
    elseif isMusicPlayingNow == true and #buffTable ~= 0 then
        --не фейдим, возможно придется повышать громкость музыки
        SetCVar("Sound_MusicVolume", 1)
        fadeFrame:SetScript("OnUpdate",nil)
    elseif isMusicPlayingNow == true and #buffTable == 0 then
        --фейдим до 40%
        if tonumber(GetCVar("Sound_MusicVolume")) > 0.75 then
            setfade(fading)
        end
        
    end
    --
    --получили таблицу с баффами
    --проверяем не играет ли музыка уже?
    --если не играет и ауры есть, то мы должны её запустить.
    --если музыка играет и ауры есть, то мы просто должны не фейдить
    --если музыка играет и аур нет, то мы должны фейдить до 40% постепенно.
    --как только видим нужную ауру и музыка все еще играет, увеличиваем громкость до 100%   ???
    --когда у нас конец боя, делаем фейд до 0%, а потом выключаем музыку.
    
    --когда у нас музыка заканчивается по времени (т.е false стоит) то мы фейдим до 0 и выключаем музыку. И ставим переменную на false на всякий случай
    --- повторить цикл.



end

local frame = CreateFrame("Frame")
frame:RegisterUnitEvent("UNIT_AURA", "player")
frame:SetScript("OnEvent", buffFinder)



local function main()
    print("Phonk Demon is working")
    song_adder()
    -- PlayMusic("InterFace\\AddOns\\PhonkDemon\\tracks\\track1.mp3")



    -- PlaySoundFile("InterFace\\AddOns\\PhonkDemon\\tracks\\track1.mp3")

end




local uploadFrame = CreateFrame("Frame")
uploadFrame:RegisterEvent("ADDON_LOADED")
uploadFrame:SetScript("OnEvent", function(self, event, addonName)
    if addonName == "PhonkDemon" then
        main()
    end
end)