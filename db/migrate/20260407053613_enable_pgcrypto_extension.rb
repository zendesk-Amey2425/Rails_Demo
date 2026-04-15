# pgcrypto provides gen_random_uuid() which Rails uses to generate UUID primary keys.
# This must run before any table using id: :uuid.
class EnablePgcryptoExtension < ActiveRecord::Migration[8.1]
  def change
    enable_extension "pgcrypto"
  end
end
