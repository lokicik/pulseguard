module ApplicationHelper
  def badge_classes_for(status)
    case status.to_s
    when "up", "success"
      "border-emerald-500/40 bg-emerald-500/10 text-emerald-100"
    when "pending"
      "border-amber-500/40 bg-amber-500/10 text-amber-100"
    else
      "border-rose-500/40 bg-rose-500/10 text-rose-100"
    end
  end
end
