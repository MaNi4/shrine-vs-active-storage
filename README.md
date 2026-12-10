# Active Storage vs Shrine

Minimálna Rails aplikácia s testami k článku [Prečo v Rails nahrávam súbory cez Shrine, a nie cez Active Storage](https://dobrovodsky.dev/sk/blog/preco-v-rails-nahravam-subory-cez-shrine).

Obe knižnice dostanú rovnaké situácie a testy overujú, ako sa správajú. Nemerajú rýchlosť a netvrdia, že jedna knižnica je lepšia.

## Spustenie

Potrebujete Ruby 4.0 a libvips.

```sh
bundle install
bin/rails test
```

Databáza (SQLite) aj nahrané súbory sú v `tmp/`. Nič netreba nastavovať.

## Štruktúra

Každá knižnica má jeden model, `ActiveStoragePost` a `ShrinePost`, s dvoma prílohami:

| Príloha | Active Storage | Shrine |
|---|---|---|
| `document`: validácia, formulár, súkromné úložisko | `has_one_attached :document, service: :private` a gem [active_storage_validations](https://github.com/igorkasyanchuk/active_storage_validations) | `DocumentUploader` |
| `cover`: orez obrázka | `has_one_attached :cover`, variant pri zobrazení | `ImageUploader` (derivatives) |

Úložiská sú v `config/storage.yml` a `config/initializers/shrine.rb`. Oba controllery dedia spoločný `PostsController` a líšia sa len modelom. Formuláre sú v `app/views/active_storage_posts/new.html.erb` a `app/views/shrine_posts/new.html.erb`.

## Čo sa overuje

| Tvrdenie | Test |
|---|---|
| Po chybe vo formulári sa súbor pri Active Storage stratí, pri Shrine zostane | `test/integration/form_resubmission_test.rb` |
| Pri priamom nahrávaní z prehliadača Active Storage súbor udrží, opustený upload však zostane v úložisku | `form_resubmission_test.rb`, `active_storage_post_test.rb` |
| Shrine validuje súbor hneď pri priradení a pozná rozmery obrázka | `shrine_post_test.rb` |
| Active Storage pri validácii rozmery obrázka ešte nemá | `active_storage_post_test.rb` |
| active_storage_validations odmietne nepovolený súbor aj príliš veľký obrázok ešte pred nahratím | `active_storage_post_test.rb` |
| Obe knižnice zistia typ súboru z obsahu, nie z prípony | `active_storage_post_test.rb`, `shrine_post_test.rb` |
| Obe knižnice ukladajú súbor natrvalo až po commite | `active_storage_post_test.rb`, `shrine_post_test.rb` |
| Obe knižnice vedia ukladať rôzne prílohy na rôzne úložiská | `active_storage_post_test.rb`, `shrine_post_test.rb` |
| Obe knižnice vedia orezať obrázok podľa súradníc | `active_storage_post_test.rb`, `shrine_post_test.rb` |
| Shrine má údaje o súbore v jednom stĺpci | `shrine_post_test.rb` |
| Active Storage pri zozname záznamov bez `with_attached_*` načítava prílohy zvlášť pre každý záznam, Shrine ich má v riadku záznamu | `active_storage_post_test.rb`, `shrine_post_test.rb` |

## Verzie

Ruby 4.0, Rails 8.1, Shrine 3.12, active_storage_validations 4.1. Presné verzie sú v `Gemfile.lock`.
