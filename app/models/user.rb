class User < ApplicationRecord
validates :username, uniqueness: true, presence: true

has_secure_password
#mount_base64_uploader :old_avatar, OldAvatarUploader
mount_base64_uploader :avatar, AvatarUploader

  has_many :photos
  has_many :photos_owned, lambda {includes(:spinoffs)}, class_name: "Photo"
  has_many :spinoffs, through: :photos
  has_many :following, foreign_key: "follower_id", class_name: "Friendship"
  has_many :followers, foreign_key: "followee_id", class_name: "Friendship"
  scope :search, -> (name){where('displayname LIKE :search', search: "%#{name}%") }
  scope :with_follow_indicator, -> (user){
    select("users.*,
      CASE WHEN 
        EXISTS (#{user.following.to_sql} AND friendships.followee_id = users.id)
        THEN TRUE
        ELSE FALSE
      END AS you_follow

     , CASE WHEN
      EXISTS (#{user.followers.to_sql} AND friendships.follower_id = users.id)
      THEN TRUE 
      ELSE FALSE
      END AS follows_you")
    }

  # users whose follow request from this user has been accepted
  def really_following
    User.joins(:followers).where(friendships: { follower_id: id, accepted: true })
  end

  # users who have requested to follow this user but have not been accepted
  def wannabe_followers
    User.joins(:following).where(friendships: { followee_id: id, accepted: [false, nil] })
  end

  # photos owned (originals posted, or spinoffs of their originals) by followed users, newest first
  def feed
    ids = really_following.pluck(:id)
    Photo.add_spinoff_counts(
      Photo.include_relations
        .where(user_id: ids)
        .or(Photo.include_relations.where(photo_id: Photo.where(user_id: ids, photo_id: nil).select(:id)))
        .newest
    )
  end


end
