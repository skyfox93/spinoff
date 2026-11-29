# Seeds the development database with users, follows, photos (backed by images already in
# Cloudinary), spinoffs and comments. Safe to re-run: it wipes existing rows first.
#
#   bin/rails db:seed
require Rails.root.join("lib", "cloudinary_images").to_s

srand(42)
puts "Clearing existing data..."
[Comment, Friendship, Photo, User].each do |model|
  model.delete_all
  ActiveRecord::Base.connection.reset_pk_sequence!(model.table_name)
end

puts "Fetching images from Cloudinary..."
assets = CloudinaryImages.search.select { |a| %w[jpg jpeg png].include?(a["format"]) }
abort "No images found in Cloudinary -- is CLOUDINARY_URL set?" if assets.empty?

AVATAR_IDS = %w[
  samples/man-portrait samples/outdoor-woman samples/upscale-face-1
  samples/smile samples/man-on-a-street samples/woman-on-a-football-field
].freeze
avatars, rest = assets.partition { |a| AVATAR_IDS.include?(a["public_id"]) }
avatars = avatars.sort_by { |a| AVATAR_IDS.index(a["public_id"]) }

# Real app uploads live at the root; edited versions of a photo share its dimensions, so
# group by size and treat the oldest in each group as the original and the rest as spinoffs.
# Cloudinary's stock samples are unrelated to each other, so each one is a standalone original,
# back-dated into the same window as the real uploads so they don't all crowd the top of the feed.
samples, uploads = rest.partition { |a| a["public_id"].start_with?("samples/", "cld-sample", "main-sample") }
upload_times = uploads.map { |a| Time.parse(a["created_at"]) }
window = (upload_times.min || 1.year.ago)..(upload_times.max || Time.current)
samples = samples.map { |a| a.merge("created_at" => Time.at(rand(window.first.to_f..window.last.to_f)).utc.iso8601) }

groups = uploads.group_by { |a| [a["width"], a["height"]] }.values + samples.map { |a| [a] }
groups = groups.map { |g| g.sort_by { |a| a["created_at"] } }.sort_by { |g| g.first["created_at"] }

puts "Creating users..."
user_data = [
  { username: "skyfox93", displayname: "Skylar S", bio: "cool guy" },
  { username: "gabby559", displayname: "Gabby", bio: "hipster" },
  { username: "jister", displayname: "Ji", bio: "ganster" },
  { username: "fredster", displayname: "Freddy", bio: "boring as heck" },
  { username: "marisol", displayname: "Marisol", bio: "film nerd, golden hour chaser" },
  { username: "theo_k", displayname: "Theo K", bio: "I only shoot black and white" },
]
users = user_data.each_with_index.map do |attrs, i|
  user = User.create!(attrs.merge(password: "password"))
  user.update_column(:avatar, CloudinaryImages.identifier(avatars[i])) if avatars[i]
  user
end
sky, gabby, ji, fred, marisol, theo = users

puts "Creating friendships..."
[
  [sky, gabby, true], [sky, ji, true], [sky, marisol, true], [sky, theo, false],
  [gabby, sky, true], [gabby, marisol, true],
  [ji, sky, true], [ji, fred, true],
  [fred, sky, false], [theo, sky, false],
  [marisol, gabby, true], [marisol, theo, true],
].each do |follower, followee, accepted|
  Friendship.create!(follower: follower, followee: followee, accepted: accepted)
end

puts "Creating photos and spinoffs..."
photos = []
groups.each_with_index do |group, i|
  original_asset, *spinoff_assets = group
  owner = users[i % users.size]
  original = Photo.create!(user: owner, like_count: rand(0..40))
  original.update_columns(file: CloudinaryImages.identifier(original_asset),
                          created_at: original_asset["created_at"], updated_at: original_asset["created_at"])
  photos << original

  spinoff_assets.each_with_index do |asset, j|
    editor = (users - [owner])[(i + j) % (users.size - 1)]
    spinoff = Photo.create!(user: editor, photo: original, like_count: rand(0..15))
    spinoff.update_columns(file: CloudinaryImages.identifier(asset),
                           created_at: asset["created_at"], updated_at: asset["created_at"])
    photos << spinoff
  end
end

puts "Creating comments..."
COMMENTS = [
  "love the colors here", "how did you get that contrast?", "the selective color is wild",
  "this is so moody", "spinning this off right now", "clarity slider doing work",
  "ok this is my new wallpaper", "the original was better tbh", "black and white suits this",
  "where was this taken?",
].freeze
photos.sample([photos.size, 25].min).each do |photo|
  rand(1..3).times do
    Comment.create!(photo: photo, user: (users - [photo.user]).sample, content: COMMENTS.sample)
  end
end

puts "Seeded #{User.count} users, #{Friendship.count} friendships, " \
     "#{Photo.where(photo_id: nil).count} originals, #{Photo.where.not(photo_id: nil).count} spinoffs, " \
     "#{Comment.count} comments."
puts "Log in as any user (e.g. skyfox93) with password: password"
