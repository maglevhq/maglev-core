# frozen_string_literal: true

module Maglev
  module Uikit
    module ImageLibrary
      class UploaderComponent < Maglev::Uikit::BaseComponent
        attr_reader :create_path, :refresh_path, :maxsize, :accept

        def initialize(create_path:, refresh_path:, maxsize: Maglev.config.asset_max_byte_size,
                       accept: Maglev.asset_accept)
          @create_path = create_path
          @refresh_path = refresh_path
          @maxsize = maxsize
          @accept = accept
        end

        def success_message
          t('maglev.editor.image_library.uploader.upload_button.success')
        end

        def error_message
          t('maglev.editor.image_library.uploader.upload_button.fail')
        end

        def too_big_error_message
          t('maglev.editor.image_library.uploader.wrong_files', limit: number_to_human_size(maxsize))
        end

        def wrong_type_error_message
          t('maglev.editor.image_library.uploader.wrong_file_types', types: accepted_extensions)
        end

        private

        def accepted_extensions
          accept.split(',').map { |type| type.split('/').last.delete_suffix('+xml').upcase }.to_sentence
        end
      end
    end
  end
end
