ad_library {Regression tests for the Project Manager Projects block.}

aa_register_case -cats {api smoke production_safe} -bugs {3180} project_manager_projects_without_developer_support {
    Render a project row through the Projects include with no Developer Support
    commands in the interpreter.
} {
    set child [interp create]
    try {
        interp eval $child {
            namespace eval parameter {}
            namespace eval pm::project {}
            namespace eval pm::status {}
            namespace eval pm::util {}
            namespace eval site_node {}
            namespace eval template::list {}

            proc apm_package_installed_p package_key {return 0}
            proc ad_conn key {return 42}
            proc parameter::get args {return f}
            proc exists_and_not_null name {
                upvar 1 $name value
                expr {[info exists value] && $value ne ""}
            }
            proc empty_string_p value {expr {$value eq ""}}
            proc pm::project::assignee_filter_select args {return {}}
            proc pm::project::default_status_open {} {return 1}
            proc pm::status::project_status_select {} {return {{Open 1}}}
            proc pm::util::get_root_folder args {return 11}
            proc util_memoize command {uplevel 1 $command}
            proc site_node::get_package_url args {return ""}
            proc site_node::get_url_from_object_id {option object_id} {
                dict get {42 /team/projects/ 43 /team/} $object_id
            }
            proc site_node::closest_ancestor_package args {return 43}
            proc acs_object_name object_id {return "Team"}
            proc lc_time_fmt {value format} {return $value}
            proc _ key {return $key}
            proc export_vars args {
                if {[lindex $args 0] eq "-form"} {
                    return ""
                }
                upvar 1 project_item_id project_item_id
                return "[lindex $args 1]?project_item_id=$project_item_id"
            }
            proc template::list::create args {
                set ::project_link_column [dict get $args -elements project_name link_url_col]
            }
            proc db_multirow {extend columns name query sql row_script} {
                if {$name ne "projects" || $query ne "project_folders"} {
                    error "Unexpected multirow query: $name $query"
                }
                uplevel 1 {
                    set project_name "Example project"
                    set project_item_id 7
                    set earliest_finish_date ""
                    set latest_finish_date ""
                    set creation_date ""
                    set start_date ""
                    set planned_end_date ""
                }
                uplevel 1 $row_script
                upvar 1 project_name name_value $::project_link_column url subsite_name subsite
                set ::project_row [list $name_value $url $subsite]
            }
            proc ad_return_template {} {set ::rendered 1}

            set package_id 42
            set rendered 0
        }

        aa_equals "Developer Support is absent from the test interpreter"             [interp eval $child {info commands ds_comment}] {}
        interp eval $child [list source [file join [acs_package_root_dir project-manager] lib projects.tcl]]
        aa_true "Projects block reaches the template" [interp eval $child {set rendered}]
        aa_equals "Project row has its display name, project link, and subsite"             [interp eval $child {set project_row}]             [list "Example project" /team/projects/one?project_item_id=7 Team]
    } finally {
        interp delete $child
    }
}
