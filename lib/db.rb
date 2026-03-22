require "active_record"
require "yaml"
require "erb"

env = ENV.fetch("RAILS_ENV", "development")
root = File.expand_path("..", __dir__)

db_config = YAML.safe_load(
  ERB.new(File.read(File.join(root, "config", "database.yml"))).result,
  permitted_classes: [],
  aliases: true
)

ActiveRecord::Base.establish_connection(db_config.fetch(env))

Dir[File.join(root, "app", "models", "**", "*.rb")].sort.each { |f| require f }
