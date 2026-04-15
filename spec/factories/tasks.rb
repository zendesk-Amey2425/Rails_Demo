FactoryBot.define do
  factory :task do
    text { Faker::Lorem.sentence(word_count: 4) }
    completed { false }

    trait :completed do
      completed { true }
    end

    trait :with_long_text do
      text { "a" * 280 }
    end
  end
end
