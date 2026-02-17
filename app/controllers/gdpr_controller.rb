class GdprController < ApplicationController
  before_action :authenticate_user!
  
  def dashboard
    @user = current_user
    @data_summary = {
      personal_data_count: 4, # email, name, phone, interests count
      interests_count: current_user.interests.count,
      account_age: time_ago_in_words(current_user.created_at),
      last_login: current_user.updated_at,
      gdpr_consent_date: current_user.gdpr_consent_date,
      marketing_consent: current_user.marketing_consent,
      data_retention_until: current_user.data_retention_date
    }
  end
  
  def export_data
    data = current_user.export_personal_data
    
    respond_to do |format|
      format.json do
        send_data data.to_json, 
                  filename: "moje_osobne_udaje_#{Date.current}.json",
                  type: 'application/json'
      end
      format.csv do
        csv_data = generate_csv_export(data)
        send_data csv_data,
                  filename: "moje_osobne_udaje_#{Date.current}.csv",
                  type: 'text/csv'
      end
    end
  end
  
  def update_consent
    if current_user.update(consent_params)
      current_user.update(gdpr_consent_date: Time.current) if consent_params[:gdpr_consent]
      redirect_to gdpr_dashboard_path, notice: 'Nastavenia súhlasu boli aktualizované.'
    else
      redirect_to gdpr_dashboard_path, alert: 'Chyba pri aktualizácii nastavení.'
    end
  end
  
  def request_deletion
    if params[:confirm_deletion] == 'ano'
      current_user.anonymize!
      sign_out current_user
      redirect_to root_path, notice: 'Váš účet bol anonymizovaný. Všetky osobné údaje boli odstránené.'
    else
      redirect_to gdpr_dashboard_path, alert: 'Pre potvrdenie vymazania napíšte "ano".'
    end
  end
  
  def download_privacy_policy
    send_file Rails.root.join('public', 'zasady_ochrany_osobnych_udajov.pdf'),
              filename: 'zasady_ochrany_osobnych_udajov.pdf',
              type: 'application/pdf'
  rescue
    redirect_to privacy_policy_path
  end
  
  private
  
  def consent_params
    params.require(:user).permit(:gdpr_consent, :marketing_consent)
  end
  
  def generate_csv_export(data)
    require 'csv'
    
    CSV.generate do |csv|
      csv << ['Typ údaju', 'Hodnota', 'Dátum vytvorenia']
      
      # User data
      csv << ['Email', data[:user_data][:email], data[:user_data][:created_at]]
      csv << ['Meno', data[:user_data][:name], data[:user_data][:created_at]]
      csv << ['Telefón', data[:user_data][:phone] || 'Neuvedené', data[:user_data][:created_at]]
      csv << ['GDPR súhlas', data[:user_data][:gdpr_consent] ? 'Áno' : 'Nie', data[:user_data][:gdpr_consent_date]]
      csv << ['Marketing súhlas', data[:user_data][:marketing_consent] ? 'Áno' : 'Nie', '']
      
      # Interests
      data[:interests].each do |interest|
        csv << ['Záujem', "#{interest[:name]} (#{interest[:kind]}) - #{interest[:food_name]}", interest[:created_at]]
      end
    end
  end
end