puts "=== Vassals and Robbers: Создание чек-листов вассалитета ==="

# Ссылки на справочники проверяем ДО создания чек-листов: условие, которое не может
# выполниться (тип предприятия переименован, земля переименована), должно ронять сид,
# а не молчать «Текущее: 0» в интерфейсе. Так уже сломалось в e5b9929: «Поле пшеницы»
# стало «Зерновыми полями», «Трактир» — «Житницей», а условия чек-листа остались
# со старыми именами и не выполнялись никогда.
#
# Земли ищем по ИМЕНИ, а не по Region::*-константам: id земли зависит от порядка
# первого появления княжества в db/seeds/countries.csv, и этот порядок уже меняли
# (89034ab поменял местами Вологодскую и Нижегородскую земли — условия стали
# проверять чужую землю).
required_plant_types = ["Зерновые поля", "Ферма", "Житница", "Плавильня"]
required_regions = ["Великое Московское княжество", "Вологодская земля", "Нижегородская земля"]

missing_plant_types = required_plant_types.reject { |name| PlantType.exists?(name: name) }
missing_regions = required_regions.reject { |name| Region.exists?(name: name) }
if missing_plant_types.any? || missing_regions.any?
  raise "VassalsAndRobbers: чек-листы вассалитета ссылаются на отсутствующие справочники — " \
        "типы предприятий: #{missing_plant_types.inspect}, земли: #{missing_regions.inspect}. " \
        "Поправь сид 2_vassal_checklists.rb под текущие названия."
end

# Чек-лист для Вятки (присоединена автоматически)
# Сюзерен чек-листа — «Русь» (при игре за одну страну это прежнее поведение)
vyatka_checklist = VassalsAndRobbers::Checklist.find_or_create_by(vassal_country_id: Country::VYATKA,
                                                                 sovereign_country_id: Country::RUS) do |checklist|
  checklist.conditions = {
    "conditions" => []
  }
  checklist.params = {}
end

# Флаг вассалитета — по паре «сюзерен ↔ вассал» (легаси-ключ синхронизируется моделью)
vyatka_checklist.set_established(true, Country.rus_country) unless vyatka_checklist.established?(Country.rus_country)

puts "Создан чек-лист для Вятки (присоединена автоматически)"

# Чек-лист для Новгорода
novgorod_checklist = VassalsAndRobbers::Checklist.find_or_create_by(vassal_country_id: Country::NOVGOROD,
                                                                   sovereign_country_id: Country::RUS) do |checklist|
  checklist.conditions = {
    "conditions" => [
      {
        "type" => "army_power",
        "requirement" => 15,
        "description" => "Суммарная мощь армии"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::NOVGOROD,
        "requirement" => 1,
        "description" => "Уровень отношений с Новгородом"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::LIVONIAN,
        "requirement" => 0,
        "description" => "Уровень отношений с Ливонией"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::SWEDEN,
        "requirement" => 0,
        "description" => "Уровень отношений со Швецией"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::NOVGOROD,
        "alliance_type" => "Наступательный союз",
        "description" => "Альянс с Новгородом"
      },
      {
        "type" => "technology",
        "technology_ids" => [Technology::OVERSEAS_TRADE, Technology::MOSCOW_THIRD_ROME],
        "description" => "Заморская торговля, Третий Рим"
      },
      {
        "type" => "trade_turnover",
        "target_country_id" => Country::LIVONIAN,
        "requirement" => 3,
        "description" => "Уровень товарооборота с Ливонией"
      },
      {
        "type" => "plant",
        "plant_type_name" => "Зерновые поля",
        "level" => 3,
        "description" => "Поля пшеницы 3 уровня"
      },
      {
        "type" => "plant",
        "plant_type_name" => "Ферма",
        "level" => 3,
        "description" => "Ферма 3 уровня"
      },
      {
        "type" => "plant",
        "plant_type_name" => "Житница",
        "level" => 3,
        "description" => "Трактир 3 уровня"
      }
    ]
  }
end
puts "Создан чек-лист для Новгорода"

# Чек-лист для Твери
tver_checklist = VassalsAndRobbers::Checklist.find_or_create_by(vassal_country_id: Country::TVER,
                                                               sovereign_country_id: Country::RUS) do |checklist|
  checklist.conditions = {
    "conditions" => [
      {
        "type" => "army_power",
        "requirement" => 12,
        "description" => "Суммарная мощь армии"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::TVER,
        "requirement" => 1,
        "description" => "Уровень отношений с Тверью"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::LITHUANIA,
        "requirement" => 0,
        "description" => "Уровень отношений с Литвой"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::NOVGOROD,
        "requirement" => 0,
        "description" => "Уровень отношений с Новгородом"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::LITHUANIA,
        "alliance_type" => "Пакт о ненападении",
        "description" => "Альянс с Литвой"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::TVER,
        "alliance_type" => "Оборонный союз",
        "description" => "Альянс с Тверью"
      },
      {
        "type" => "trade_turnover",
        "target_country_id" => Country::LITHUANIA,
        "requirement" => 2,
        "description" => "Объем товарооборота с Литвой"
      }
    ]
  }
end
puts "Создан чек-лист для Твери"

# Чек-лист для Перми
perm_checklist = VassalsAndRobbers::Checklist.find_or_create_by(vassal_country_id: Country::PERMIAN,
                                                               sovereign_country_id: Country::RUS) do |checklist|
  checklist.conditions = {
    "conditions" => [
      {
        "type" => "army_power",
        "requirement" => 8,
        "description" => "Суммарная мощь армии"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::PERMIAN,
        "requirement" => 2,
        "description" => "Отношения с Пермью"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::KAZAN,
        "requirement" => 2,
        "description" => "Отношения с Казанью"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::KAZAN,
        "alliance_type" => "Оборонный союз",
        "description" => "Альянс с Казанью"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::PERMIAN,
        "alliance_type" => "Оборонный союз",
        "description" => "Альянс с Пермью"
      },
      {
        "type" => "technology",
        "technology_ids" => [Technology::CRAFTSMEN, Technology::BALLISTICS],
        "description" => "Ремесловые люди, Баллистика"
      },
      {
        "type" => "trade_turnover",
        "target_country_id" => Country::KAZAN,
        "requirement" => 2,
        "description" => "Минимальный объем товарооборота с Казанью"
      },
      {
        "type" => "plant",
        "plant_type_name" => "Плавильня",
        "level" => 3,
        "description" => "Плавильня 3 уровня"
      },
      {
        "type" => "public_order",
        "region_name" => "Вологодская земля",
        "requirement" => 5,
        "description" => "Уровень Общественного порядка в Вологодском княжестве"
      },
      {
        "type" => "building",
        "settlement_name" => "Нижний Новгород",
        "building_type" => "Кремль",
        "level" => 1,
        "description" => "Нижний Новгород — Крепость 1 уровня"
      },
      {
        "type" => "building",
        "settlement_name" => "Арзамас",
        "building_type" => "Кремль",
        "level" => 1,
        "description" => "Арзамас — Крепость 1 уровня"
      }
    ]
  }
end
puts "Создан чек-лист для Перми"

# Чек-лист для Рязани
ryazan_checklist = VassalsAndRobbers::Checklist.find_or_create_by(vassal_country_id: Country::RYAZAN,
                                                                 sovereign_country_id: Country::RUS) do |checklist|
  checklist.conditions = {
    "conditions" => [
      {
        "type" => "relations",
        "target_country_id" => Country::RYAZAN,
        "requirement" => 1,
        "description" => "Отношения с Москвой"
      },
      {
        "type" => "relations",
        "target_country_id" => Country::HORDE,
        "requirement" => 0,
        "description" => "Отношения с Ордой"
      },
      {
        "type" => "alliance",
        "target_country_id" => Country::HORDE,
        "alliance_type" => "Пакт о ненападении",
        "description" => "Альянс с Ордой"
      },
      {
        "type" => "trade_turnover",
        "target_country_id" => Country::HORDE,
        "requirement" => 2,
        "description" => "Объем товарооборота с Ордой"
      },
      {
        "type" => "trade_turnover",
        "target_country_id" => Country::CRIMEA,
        "requirement" => 1,
        "description" => "Объем товарооборота с Крымским ханством"
      },
      {
        "type" => "public_order",
        "region_name" => "Великое Московское княжество",
        "requirement" => 6,
        "description" => "Уровень Общественного порядка"
      },
      {
        "type" => "public_order",
        "region_name" => "Нижегородская земля",
        "requirement" => 4,
        "description" => "Уровень Общественного порядка"
      }
    ]
  }
end
puts "Создан чек-лист для Рязани"

puts "=== Чек-листы вассалитета созданы ==="

