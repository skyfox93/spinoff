require Rails.root.join("lib", "cloudinary_images").to_s

namespace :cloudinary do
  desc "List Cloudinary images, optionally under a public_id prefix: rake cloudinary:list[samples]"
  task :list, [:prefix] => :environment do |_t, args|
    assets = CloudinaryImages.search(args[:prefix])
    assets.each do |asset|
      puts [asset["asset_id"], asset["public_id"], asset["bytes"], asset["created_at"], asset["secure_url"]].join(" ")
    end
    puts "#{assets.size} image(s)"
  end
end
